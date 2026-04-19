# Detailed system design (PRD-aligned target)

**Product:** i_was_there  
**Audience:** Engineering, architecture, QA, compliance  
**Source:** Derived from [`PRD.md`](./PRD.md) and aligned with [`SYSTEM_DESIGN.md`](./SYSTEM_DESIGN.md) (current implementation).  
**Status:** Target architecture for subscription tiers, payments, and gating—not a guarantee that every item is implemented yet.

---

## 1. Purpose and document relationships

| Document | Role |
|----------|------|
| **PRD** | Business rules: tiers, caps, payments region, lifecycle, localization scope. |
| **SYSTEM_DESIGN.md** | As-built: clean architecture, Drift tables, Workmanager, sync pipeline today. |
| **This document** | Engineering blueprint: how to implement PRD rules in code—components, data, flows, and integration points. |

**Design principle:** Subscription and tier rules are enforced in **domain use cases** and **background entry points**, not only in UI. UI reflects state; **entitlement resolution** is centralized so foreground, background isolate, and restore paths stay consistent.

---

## 2. System context (extended)

The PRD adds **billing**, **identity for paid users**, and **strict capability gating**. External actors beyond the current diagram:

```mermaid
flowchart LR
  User([User])
  App[i_was_there]
  GCal[Google Calendar API]
  GAuth[Google Sign-In]
  Wallet[Mobile wallet APIs]
  BillBackend[Subscription backend]
  FB[Firebase Remote Config]
  Store[App stores]

  User --> App
  App --> GCal
  App --> GAuth
  App --> Wallet
  App --> BillBackend
  App --> FB
  User --> Store
```

| External system | PRD-driven usage |
|-----------------|------------------|
| **Mobile wallets** (e.g. bKash, Nagad) | Initiate ৳10/month payment; receive success/failure callbacks or deep links per provider contract. |
| **Subscription backend** | Source of truth for *active subscription* window, renewal, cancellation (exact shape TBD—see §12). |
| **Google OAuth / Calendar** | Paid tier: sign-in required for purchase activation path; Calendar sync only when entitled + user-enabled. |

---

## 3. Tier and capability model

### 3.1 Logical tiers

| Tier | Identity | Max places | Location modes | Google Calendar sync | Background work |
|------|------------|------------|----------------|----------------------|-----------------|
| **Free** | Optional; anonymous/local OK | **2** (hard cap) | Foreground / in-session only | **Off** (product rule) | **None** |
| **Paid** | Google **or** email **required** | Default **unlimited** until product sets a cap | Foreground + background (if OS allows) | **On** when user enables + signed in as required | **Yes**: periodic checks + sync pipeline |

### 3.2 Capability keys (for implementation)

Use a small **enum** or sealed type in domain (e.g. `EntitlementCapability`)—not stringly-typed flags scattered across widgets:

- `canAddPlace` — false when free and `placeCount >= 2`
- `canUseBackgroundLocation` — true only when paid **and** subscription active **and** OS background permission granted (permission is orthogonal but required to *run* work)
- `canUseGoogleCalendarSync` — true only when paid **and** subscription active **and** Google account satisfies sync prerequisites
- `requiresRegistrationForPurchase` — paid path only

**Rule:** `canUseBackgroundLocation` and Workmanager scheduling must agree: if false, **no** periodic location task registration or **immediate cancel** of scheduled work on downgrade (PRD §6).

---

## 4. Architectural layering (unchanged, extended)

```
presentation → domain ← data
```

**New or extended domain concepts:**

| Concept | Responsibility |
|---------|----------------|
| **Entitlement / subscription** | Resolve tier, subscription window, and derived capabilities. **No** Flutter imports. |
| **Identity (paid)** | Abstract “signed-in user” for Google vs email—interfaces only; implementations in data. |
| **Billing** | Abstract “start checkout”, “refresh subscription state”, “handle provider callback”—interfaces + use cases. |

**Presentation:** Blocs call use cases only. Paywall modals and settings education are **views** over entitlement state.

**Data:** Wallet SDKs, HTTP to subscription backend, secure token/receipt storage, mapping to domain entities.

**Existing stub:** `lib/core/premium/premium_status.dart` (`backgroundLocationPremiumEnabled`) should evolve into—or delegate to—**the same entitlement resolution** used by domain (see §8) so the background isolate does not fork business rules.

---

## 5. Data design

### 5.1 Local persistence (Drift + preferences)

**Current** (`SYSTEM_DESIGN.md`): Places, Presences, SyncRecords, Settings; onboarding in SharedPreferences.

**Target additions (conceptual—schema details belong in migrations):**

| Concern | Suggested approach |
|---------|-------------------|
| **Subscription snapshot** | Store last-known `activeUntil`, `productId`, `provider`, `lastVerifiedAt` for offline UX and strict gating. Backend remains authority; app refreshes on launch and after purchase. |
| **Tier cache** | Derived from subscription + defaults to **free** if unknown/expired. |
| **Identity link** | For paid users: stable `userId` or provider subject id **without** putting PII in domain entities unnecessarily—maps in data mappers only. |
| **Place count** | Already derivable from Places table; enforce cap in **AddPlace** (or dedicated `EnsureCanAddPlace`) use case. |

**PRD §5 restore/import:** Enforce **2-place cap after restore** with user resolution (no silent delete)—surface a **resolution flow** (trim/rename) before normal add-place UX proceeds.

### 5.2 Settings keys (Drift or equivalent)

Extend existing Settings pattern for:

- Locale (already in scope)
- Calendar sync user toggle (existing; **must** be ignored for capability when tier is free)
- Optional: “last background permission nag dismissed” is **not** a substitute for PRD §3.2 **re-prompt every launch** until granted—use launch count / cold-start flag, not permanent dismiss

---

## 6. Entitlement resolution

### 6.1 Single resolution pipeline

Introduce a **domain-level** contract, e.g. `EntitlementResolver` or `GetCurrentEntitlements` use case, returning a value object:

- `tier: Free | Paid`
- `subscriptionStatus: unknown | active | lapsed | pending`
- `capabilities: Set<EntitlementCapability>` or structured booleans
- `blockingReasons` for UX (e.g. `placeLimitReached`, `subscriptionExpired`, `backgroundPermissionMissing`)

**Inputs:**

- Local subscription snapshot
- Optional fresh fetch from backend (if network)
- Place count (from `PlaceRepository`)
- Google sign-in state (from auth abstraction)
- OS permission state (injected via platform port **from data**, not Flutter in domain)

### 6.2 Source of truth

- **PRD §4:** Subscription state is **source of truth** for gating workers and remote sync.
- Default **strict** behavior: on lapse, **immediately** withdraw paid capabilities (PRD §6).
- Optional grace period is an **explicit** future product decision (PRD §9.5)—v1 assumes **none**.

---

## 7. Feature gating matrix

| User action / system behavior | Free | Paid (active) | Paid (lapsed) |
|--------------------------------|------|---------------|---------------|
| Add place (1st–2nd) | ✅ | ✅ | Per downgrade policy if `places > 2` (PRD §6) |
| Add 3rd place | ❌ → paywall modal | ✅ (if unlimited) | Per downgrade policy |
| Foreground location / manual attendance | ✅ | ✅ | ✅ (local) |
| Auto presence from foreground session | ✅ per policy | ✅ | ✅ |
| Background Workmanager location task | ❌ | ✅ if OS permission | ❌ |
| Google Calendar sync | ❌ | ✅ if enabled + account | ❌ new outbound |
| In-app notifications (foreground use) | ✅ | ✅ | ✅ |

---

## 8. Integration: background isolate

Background entry points **must** re-check entitlement **without** relying on UI:

1. If subscription not active → **do not** run location-based auto presence; **do not** enqueue sync (beyond local bookkeeping if any).
2. If paid but `backgroundLocationPremiumEnabled`-equivalent is false → skip (already partially stubbed in `background_task.dart`).
3. On downgrade, **cancel** periodic tasks per platform policy (PRD §6).

**Dependency note:** Workmanager isolate cannot use `getIt`; today the code constructs dependencies explicitly—**entitlement check** should be a **pure function** or small data read + static config to avoid duplicating DI trees.

---

## 9. Google Calendar sync pipeline

Align with PRD §3.3:

- **Free:** Sync remains **off** at product level—`SyncPendingToGoogleUseCase` (or scheduler) should **no-op** if `canUseGoogleCalendarSync` is false, even if a legacy toggle exists in DB (migration may force toggle off for free tier).
- **Paid lapsed:** Stop creating new outbound events; local presences retained; pending queue behavior = **stop processing** until re-subscribed (strict).

Existing sequence (UC → SyncRepository → CalendarSyncService) stays; add a **guard** at UC or scheduler entry.

---

## 10. Places: hard cap (free)

**Where to enforce:** `AddPlace` (or preceding `ValidatePlaceLimit`) use case:

- Load count of places; if tier is free and `count >= 2`, **fail** with a domain-typed outcome (e.g. `PlaceLimitReached`) that presentation maps to the **modal** with upgrade CTA (PRD §3.1, §3.5).

**Edit/rename:** Allowed without counting as new place (PRD §5).

---

## 11. Payments and registration (high level)

### 11.1 Order of operations (open in PRD)

Two acceptable patterns; pick one in implementation:

- **A:** Wallet checkout → success → require Google/email registration to **activate** entitlement.
- **B:** Registration → wallet checkout → activate.

Domain should model **states** independently so UI can swap order without rewriting rules.

### 11.2 Wallet abstraction

- **Domain:** `BillingRepository` / use cases: `StartSubscriptionPurchase`, `RefreshSubscriptionStatus`, `HandlePurchaseCallback` (payload model, not raw JSON in domain).
- **Data:** Provider-specific SDKs, server verification, secure storage of receipts/tokens.

### 11.3 Region and pricing

- **৳10/month**, **Bangladesh only** (PRD): server or client config should reject or hide purchase outside region if required by compliance.

---

## 12. Subscription backend (engineering placeholder)

Until finalized, design for:

- **REST** or **Firebase**-backed verification of receipts
- Idempotent **webhook** or **polling** for renewal/failure
- **Device binding** policy (how many devices per subscription)—**open** unless PRD adds it

Document the chosen protocol in a short **Payments / Billing appendix** when ready; this system design assumes **server-verified** active window.

---

## 13. UX flows (behavioral)

### 13.1 Third place attempt (free)

```mermaid
sequenceDiagram
  participant UI as Places UI
  participant B as PlaceBloc
  participant UC as AddPlace
  participant E as Entitlement

  UI->>B: AddPlaceRequested
  B->>E: resolve capabilities
  E-->>B: canAddPlace=false
  B-->>UI: state with PlaceLimitReached
  UI->>UI: Show upgrade modal (EN/BN)
```

### 13.2 Paid user, background permission missing (every launch)

- On cold start / main entry: if paid + active + background not granted → **blocking or prominent** education + deep link to app settings (PRD §2, §3.5).
- **Not** a one-time dismiss—repeat until granted or subscription ends.

### 13.3 Downgrade / lapse

```mermaid
flowchart TD
  A[Subscription lapsed detected] --> B[Cancel background workers]
  B --> C[Disable GCal outbound processing]
  C --> D{Places count > 2?}
  D -- Yes --> E[Apply chosen policy A/B/C from PRD §6]
  D -- No --> F[Continue free tier flows]
```

Do **not** implement destructive auto-delete until product selects **A/B/C** (PRD §6).

---

## 14. Localization and compliance

- **EN + BN** for: permissions copy, paywalls, subscription screens, wallet errors, downgrade messaging (PRD §7).
- **Stores:** Background location rationale, Data safety / privacy labels, optional demo assets per store rules (PRD §7).
- **Privacy copy:** Align with PRD §4—local vs Google-transmitted data; map to in-app settings and onboarding.

---

## 15. Non-functional requirements (engineering mapping)

| PRD theme | Design response |
|-----------|-----------------|
| **Privacy** | Disclosure strings owned by presentation; data minimization in logs; no PII in analytics without policy. |
| **Reliability** | Subscription refresh on launch + after purchase; conservative default = **not paid** if ambiguous (strict gate). |
| **Support** | Map wallet error codes to user-facing **FAQ / contact** routes (presentation). |

---

## 16. Testing strategy (target)

- **Unit:** Entitlement resolver—matrix of tier × place count × subscription snapshot × permission flags.
- **Use case:** AddPlace rejects at 3rd place for free; accepts when paid.
- **Bloc:** States emit paywall vs success; no repository calls from widgets.
- **Background:** Isolate tests or harness mocking DB + entitlement snapshot for skip vs run.

---

## 17. Migration from current codebase

1. Replace `backgroundLocationPremiumEnabled() => false` with entitlement tied to **subscription state** (and keep a **dev override** if needed).
2. Add billing + subscription persistence modules in **data**; domain interfaces first.
3. Wire **guards** into: Workmanager registration in `main`/app start, `SyncScheduler` / `PendingCalendarSyncService`, `AddPlace`.
4. Implement **paywall** UI as separate small widgets under `presentation/` per project rules (≤90 lines, no logic in widgets).
5. Force calendar sync toggle **off** and hidden or disabled for free tier in settings UX.

---

## 18. Traceability (PRD → this document)

| PRD section | Design sections |
|-------------|-----------------|
| §2 Personas & tiers | §3, §7 |
| §3 Functional requirements | §7, §9, §10, §11, §13 |
| §4 Non-functional | §15 |
| §5 Hard cap edge cases | §5.1, §10 |
| §6 Subscription lifecycle | §6, §8, §9, §13.3 |
| §7 Localization & stores | §14 |
| §8 Out of scope | Implicit—no web/desktop in scope |
| §9 Open questions | §19 |

---

## 19. Open product decisions (blockers called out in PRD)

Implement **interfaces** that can absorb these without rewiring every caller:

1. **Paid place limit:** Unlimited vs numeric cap—`EntitlementResolver` should read from **remote config or server** if cap is introduced.
2. **Downgrade with >2 places:** Choose **A**, **B**, or **C** (PRD §6)—drives a dedicated **DowngradeResolution** flow and possibly new Settings/Places UI.
3. **Wallet UX:** Single vs multi-provider; MVP verification—**BillingRepository** implementation swaps.
4. **Email auth provider:** Firebase Auth vs other—behind `AuthRepository` in data.
5. **Grace period:** Default none; if added later, extend subscription snapshot model and resolver only.

---

## 20. Document control

| Version | Date | Notes |
|---------|------|--------|
| 1.0 | 2026-04-14 | Initial detailed design from PRD v1.0; complements `SYSTEM_DESIGN.md`. |

*When implementation catches up, update `SYSTEM_DESIGN.md` or cross-link new modules (billing, entitlements) in its “Key file map” section.*
