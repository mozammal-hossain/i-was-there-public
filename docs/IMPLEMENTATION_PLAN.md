# Implementation plan (detailed)

**Product:** i_was_there  
**Audience:** Implementers, QA, reviewers  
**Source:** [`PRD.md`](./PRD.md), [`SYSTEM_DESIGN_V2.md`](./SYSTEM_DESIGN_V2.md), [`SYSTEM_DESIGN.md`](./SYSTEM_DESIGN.md).

This document is written so an engineer can execute work **without re-deriving architecture**. Follow project rules under `.cursor/rules/` (Bloc-only state, use cases from Blocs, no repository calls from Blocs, `getIt` for deps, `AppRoutes` only, widgets ≤90 lines, FVM for all Flutter/Dart commands).

**How to use:** Complete phases in order unless a section explicitly allows parallel work. Check off **Definition of done** before merging a phase.

---

## 1. Non-negotiables (quick checklist)

| Rule | Implication for this project |
|------|------------------------------|
| No logic in widgets | Only `context.read<XBloc>().add(...)` and rendering; no `if (isPremium)` business branching beyond displaying state. |
| Blocs call use cases only | Never `getIt<PlaceRepository>()` from a Bloc. |
| Domain is pure Dart | No Flutter, Drift, Dio, `package:geolocator` in `lib/domain/`. |
| Entitlement in one place | `GetCurrentEntitlements` (name may vary) is the single composition point for tier + subscription + counts + auth + permission inputs. |
| Background isolate | No `getIt` in `background_task.dart`; reuse `AppDatabase()` + impls as today, but entitlement must be computable from **DB + small reads** (see §6). |

---

## 2. Current codebase map (anchors)

Use these **real paths** when wiring new code.

| Concern | Location |
|---------|----------|
| Router | `lib/core/router/app_router.dart`, paths in `lib/core/router/app_routes.dart` |
| DI | `lib/core/di/injection.dart`, generated `injection.config.dart` |
| DB schema | `lib/data/database/app_database.dart` (schema version **1** today) |
| Premium stub | `lib/core/premium/premium_status.dart` (`backgroundLocationPremiumEnabled` → `false`) |
| Workmanager | `lib/core/background/background_task.dart` — `callbackDispatcher`, `runBackgroundLocationCheck`, `runDedicatedBackgroundSync`, `registerBackgroundTask` |
| Add place use case | `lib/domain/places/use_cases/add_place_use_case.dart` (currently only calls `_repository.addPlace`) |
| Add place UI flow | `AddPlaceFlowPage` → `DashboardAddRequested` → `DashboardBloc._onAdd` → `AddPlaceUseCase` |
| Foreground sync entry | `lib/data/sync/sync_scheduler.dart` (`SyncScheduler.syncIfNeeded`) |
| Sync use case | `lib/domain/sync/use_cases/sync_pending_to_google_use_case.dart` |
| App startup | `lib/main.dart` — `registerBackgroundTask()`, `PendingCalendarSyncService.syncIfNeeded()` |

---

## 3. Target module layout (what to add)

Approximate tree (names can be tweaked but keep the same layering):

```
lib/domain/entitlement/   # or subscription/
  entities/
    entitlement_snapshot.dart      # subscription fields (pure Dart)
    entitlement_result.dart         # tier, status, capabilities, blocking reasons
  repositories/
    subscription_repository.dart    # read/write local snapshot; refresh from remote TBD
  use_cases/
    get_current_entitlements.dart

lib/domain/billing/        # when starting Phase 4
  repositories/
    billing_repository.dart
  use_cases/
    start_subscription_purchase.dart
    refresh_subscription_status.dart
    handle_purchase_callback.dart

lib/domain/auth/           # if not already structured; paid identity
  repositories/
    auth_repository.dart   # "current user" for paid path

lib/data/entitlement/
  repositories/
    subscription_repository_impl.dart
  mappers/
    ...

lib/data/auth/             # Firebase or other — implementation only
```

**Router:** New screens (paywall, subscription, downgrade resolution) get routes in `app_routes.dart` and branches in `app_router.dart`.

---

## 4. Domain model specification (Phase 0)

### 4.1 Types to define (pure Dart)

1. **`SubscriptionTier`** — `free` | `paid` (sealed / enum).
2. **`SubscriptionStatus`** — at minimum: `unknown`, `active`, `lapsed`, `pending` (align names with backend later).
3. **`EntitlementCapability`** — e.g. `canAddPlace`, `canUseBackgroundLocation`, `canUseGoogleCalendarSync`, `requiresRegistrationForPurchase` — or a structured object with bools derived in one place (V2 §3.2).
4. **`EntitlementResult`** (or `CurrentEntitlements`) — contains:
   - `tier`, `subscriptionStatus`
   - `capabilities` (or explicit getters)
   - `blockingReasons` — enum or sealed for UX: `placeLimitReached`, `subscriptionExpired`, `backgroundPermissionMissing`, `googleAccountMissing`, etc.
5. **`EntitlementSnapshot`** (entity) — fields persisted locally, e.g.:
   - `activeUntil` (DateTime?)
   - `productId` / `provider` / `lastVerifiedAt`
   - Raw fields **stay in data mappers**; domain entity holds only what the resolver needs.

**Parameter rule:** If `GetCurrentEntitlements` needs more than three inputs, introduce a single **`EntitlementContext`** or pass **`EntitlementSnapshot`** + small ports — do not add five positional parameters.

### 4.2 Ports (interfaces) — domain

| Port | Responsibility |
|------|----------------|
| `SubscriptionRepository` | Read/write `EntitlementSnapshot` (or equivalent entity). |
| `AuthSessionRepository` or `AuthRepository` | `isRegisteredForPaid`, `currentUserId` — minimal surface for resolver. |
| `LocationPermissionInfo` / `BackgroundLocationPort` | `bool isBackgroundPermissionGranted` — **implemented in data** using platform APIs; **no Flutter types in domain**. |

`PlaceRepository` already exists — resolver calls `getPlaces().length` or add `getPlaceCount()` if you want to avoid loading full lists.

### 4.3 `GetCurrentEntitlements` use case

**Inputs:** Combine subscription snapshot + place count + auth + background permission.

**Logic (strict):**

1. Load snapshot from `SubscriptionRepository`.
2. Determine `subscriptionStatus`: if missing/ambiguous → treat as **not active** for paid features (PRD §4).
3. `tier`: if active paid window → `paid`, else `free`.
4. `canAddPlace`: `false` iff `tier == free` **and** `placeCount >= 2`.
5. `canUseBackgroundLocation`: `true` iff `tier == paid` **and** subscription **active** **and** OS background permission granted (V2 §3.2).
6. `canUseGoogleCalendarSync`: `true` iff `tier == paid` **and** active **and** user toggle semantics + Google account satisfied — **ignore** DB toggle alone when tier is free (PRD §3.3).

**Output:** `EntitlementResult`.

### 4.4 Unit tests (required before Phase 1 ends)

Create `test/domain/entitlement/get_current_entitlements_test.dart` with a **fake** `SubscriptionRepository` and fake ports. Matrix examples:

| Snapshot | Places | BG perm | Expected `canAddPlace` | Expected `canUseBackgroundLocation` | Expected `canUseGoogleCalendarSync` |
|----------|--------|---------|------------------------|--------------------------------------|--------------------------------------|
| Free / no sub | 0 | false | true | false | false |
| Free / no sub | 2 | false | false | false | false |
| Paid active | 10 | true | true | true | true if Google prereqs mocked true |
| Paid lapsed | 10 | true | true* | false | false |

\*Subject to downgrade policy for >2 places (Phase 6); until decided, document expected behavior in test comments.

### 4.5 DI

Annotate `GetCurrentEntitlements` with `@injectable`, register new repositories in `data` with `@LazySingleton(as: ...)`. Run:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

---

## 5. Phase 1 — Persistence and ports

### 5.1 Drift migration

1. Open `lib/data/database/app_database.dart`.
2. Add a table **or** extend `Settings` with structured keys — **prefer a dedicated `SubscriptionSnapshot` table** for clarity (one row) over many `Settings` keys.
3. Bump `schemaVersion` from **1** to **2** (or next).
4. Add `MigrationStrategy` in `AppDatabase` with `onUpgrade`: create new table; optional backfill defaults.
5. Run:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

Follow `.cursor/skills/drift-migration/SKILL.md` if present.

### 5.2 Data layer

1. `SubscriptionRepositoryImpl` reads/writes Drift row(s), maps to domain `EntitlementSnapshot` via mapper (`lib/data/.../mappers/`).
2. Implement `BackgroundLocationPort` in `data` (wrap existing permission checks if any; else add minimal platform check).
3. **Auth port:** If paid registration is Phase 5, stub implementation returning `anonymous` until Firebase/email exists.

### 5.3 Replace `premium_status.dart` behavior

**Goal:** `background_task.dart` and main app agree on rules.

**Pattern A (preferred):** Extract **pure function** in domain or `lib/core/entitlement/` (still no Flutter):

```text
bool computeCanUseBackgroundLocation(EntitlementResult r);
```

Call it from `GetCurrentEntitlements` and from a **thin** function in `premium_status.dart` that:

1. Opens `AppDatabase()`
2. Loads snapshot via same query as repository (or instantiate `SubscriptionRepositoryImpl(db)` — **no getIt**)
3. Reads place count (via `PlaceRepositoryImpl` or count query)
4. Reads permission via data helper
5. Returns whether background check should run

**Pattern B:** Duplicate minimal SQL in `premium_status` — **avoid** unless unavoidable; if used, add a comment pointing to the single formula in domain.

**Dev override:** `kDebugMode && const bool.fromEnvironment('FORCE_PREMIUM')` — optional; must never ship enabled in release.

### 5.4 Definition of done — Phase 1

- [ ] Migration runs on fresh install and upgrade from v1.
- [ ] `GetCurrentEntitlements` uses real local data in app isolate.
- [ ] `backgroundLocationPremiumEnabled()` matches `EntitlementResult.canUseBackgroundLocation` for same DB state (integration test or manual matrix).

---

## 6. Phase 2 — Gating (places, workers, sync)

### 6.1 Add place — use case is the gate

**Change `AddPlaceUseCase`** (`lib/domain/places/use_cases/add_place_use_case.dart`):

1. Inject `GetCurrentEntitlements` (or a dedicated `EnsureCanAddPlaceUseCase` that only checks limit — acceptable if it still calls the same resolver internally).
2. Before `_repository.addPlace(place)`:
   - Call resolver.
   - If `!result.capabilities.canAddPlace` (or equivalent), **throw** `PlaceLimitReachedException` **or** return sealed `AddPlaceResult.failure(PlaceLimitReached())` — pick one style and use consistently in `DashboardBloc`.

**Do not** only check in the UI — PRD requires domain enforcement.

**DashboardBloc** (`lib/presentation/dashboard/bloc/dashboard_bloc.dart`):

- Catch `PlaceLimitReachedException` (or match failure) and emit state that includes **paywall signal** (new field on `DashboardState` or dedicated state variant — prefer sealed `DashboardState` slices if you refactor, or `placeLimitReached: true` flag cleared on next load).

### 6.2 Workmanager — register only when entitled

**File:** `lib/core/background/background_task.dart` and **`registerBackgroundTask`** in `main.dart`.

Today `registerBackgroundTask()` **always** registers periodic tasks. You must:

1. After entitlements are available at startup, **either**:
   - **Option A:** Call `Workmanager().cancelAll()` / `cancelByUniqueName` when `!canUseBackgroundLocation`, and register when `true`.
   - **Option B:** Keep registration but let `runBackgroundLocationCheck` exit immediately (already partially true via `premium_status`) — **insufficient alone** for battery/policy; prefer **cancel on downgrade** per PRD §6.

2. On **subscription lapsed** (detected when refreshing snapshot), cancel periodic tasks (same API).

**Task names** already in code: `periodic_location_check` / `i_was_there_location_check`, `periodic_background_sync` / `i_was_there_background_sync` — use matching `cancelByUniqueName` if API supports it.

3. **Dedicated sync task** (`runDedicatedBackgroundSync`): Should also no-op if `!canUseGoogleCalendarSync` — either check entitlement at start of `_syncIfNeeded` or split helper shared with foreground.

### 6.3 Foreground sync — `SyncScheduler`

**File:** `lib/data/sync/sync_scheduler.dart`

At start of `syncIfNeeded()`:

1. Inject `GetCurrentEntitlements` (or smaller `CanUseGoogleCalendarSync` query use case).
2. If `!canUseGoogleCalendarSync`, **return** before reading settings (or after — but settings toggle must **not** enable sync for free tier).

### 6.4 `SyncPendingToGoogleUseCase`

**File:** `lib/domain/sync/use_cases/sync_pending_to_google_use_case.dart`

Add guard as **defense in depth**:

- First line: call entitlement check (inject use case); if cannot sync, return.
- Keeps background/foreground callers safe even if one path forgets to check.

### 6.5 Settings UI — calendar toggle

**Presentation:** `SettingsBloc` / settings page — **disable or hide** “Google Calendar sync” when `tier == free`. Load entitlements on screen open (event → use case).

**Data migration:** On upgrade, if user was free and toggle was true, set toggle false in Drift (migration or one-time use case on launch).

### 6.6 Definition of done — Phase 2

- [ ] Third place insert blocked in `AddPlaceUseCase` with typed outcome.
- [ ] `SyncScheduler` and `SyncPendingToGoogleUseCase` do not sync for free tier.
- [ ] Workmanager tasks canceled or not scheduled when not entitled; verified by logs on downgrade path (manual OK for v1).

---

## 7. Phase 3 — Presentation (paywall, launch nag)

### 7.1 Third place paywall

1. **State:** Extend `DashboardState` (or equivalent) with e.g. `showUpgradePaywall: bool` or sealed variant.
2. **Bloc:** On place limit failure, set flag; add `DashboardUpgradePaywallDismissed` event to clear.
3. **UI:** New widget in `lib/presentation/dashboard/widgets/` — modal content only; strings via ARB (`add-localization` skill).
4. **Router:** Paywall does not need a new route if modal; if full screen, add `AppRoutes.subscriptionPaywall` (example name — use real enum in `app_routes.dart`).

### 7.2 Paid user, background permission missing (every launch)

**PRD:** Re-prompt every cold start until granted or subscription ends.

**Implementation sketch:**

1. **App shell:** `MainShell` or root `BlocListener` listening to an **`AppEntitlementBloc`** or reusing **`SettingsBloc`** — pick **one** owner to avoid duplicate logic.
2. On **`AppLifecycleState.resumed`** or first frame after cold start, dispatch **`BackgroundPermissionGateChecked`** event.
3. Bloc calls `GetCurrentEntitlements` + platform to see if background is missing; if `paid && active && !bg`, emit `ShowBackgroundPermissionEducation`.
4. **Listener** opens dialog or full-screen with “Open settings” using `app_settings` or `openAppSettings()` from your existing stack — **no** “don’t show again” that persists forever.

### 7.3 Definition of done — Phase 3

- [ ] EN + BN strings for paywall and permission education.
- [ ] No business `if` chains in widgets; only Bloc state switches.
- [ ] Widget files ≤90 lines.

---

## 8. Phase 4 — Billing

### 8.1 Domain contracts

1. `BillingRepository` with methods matching product flow (names illustrative):
   - `Future<void> startPurchase()` / `Future<PurchaseSession> startSubscription(...)`
   - `Future<void> refreshStatus()`
   - `Future<void> handleCallback(PurchaseCallbackPayload)` — **typed** class in domain, built from data layer.

2. Use cases: thin wrappers calling repository; **Bloc** calls use cases only.

### 8.2 Data layer

1. Wallet SDK / deep links — live under `lib/data/billing/`.
2. Persist server response into `SubscriptionRepository` snapshot.
3. **BD-only:** Check locale/region or SIM/country API if required; reject with domain error.

### 8.3 Stub for parallel development

Until backend exists:

- `FakeBillingRepository` returns success after delay for UI tests.
- Or `NoOpBillingRepository` that throws `BillingNotConfigured`.

### 8.4 Definition of done — Phase 4

- [ ] Successful purchase writes snapshot and next `GetCurrentEntitlements` shows paid.
- [ ] Failure produces user-visible message + logging (no silent catch).

---

## 9. Phase 5 — Registration (Google / email)

1. Implement `AuthRepository` in data (Firebase Auth recommended per PRD open question).
2. **Order A vs B** (PRD): Either wallet→register or register→wallet — **Bloc flow** differs; **domain** rules stay: `requiresRegistrationForPurchase` until both subscription active and identity linked.
3. Gate **paid activation** completion on `AuthRepository.isSignedIn` (or equivalent).

### Definition of done

- [ ] Cannot mark subscription “fully active” for paid features without registered identity (per PRD).

---

## 10. Phase 6 — Downgrade and >2 places

**Blocked on product:** Choose **A**, **B**, or **C** from PRD §6.

| Option | Implementer action |
|--------|---------------------|
| **A** | Block core flows until user deletes down to 2 places; show list with delete required. |
| **B** | Mark extras read-only / hidden; no delete auto. |
| **C** | Auto-archive newest until ≤2 — **only after explicit product approval** (avoid silent loss). |

**Always (no option):** On lapse — cancel Workmanager, stop outbound GCal in scheduler + use case, set snapshot to lapsed.

---

## 11. Phase 7 — Restore, i18n, stores

### 11.1 Restore / import

After restore, run **place count** + entitlement resolution:

- If `> 2` places for free tier, show **resolution screen** (new route) — user picks which to keep/delete — **no silent trim**.

### 11.2 Localization

All new strings: `lib/l10n/app_en.arb` + `lib/l10n/app_bn.arb`; run `fvm flutter gen-l10n` if needed.

### 11.3 Store compliance checklist

- [ ] Play Console: Data safety form matches local + Google data.
- [ ] Background location declaration + in-app video if required.
- [ ] App Store privacy nutrition labels equivalent.

---

## 12. Testing commands

```bash
fvm flutter test
fvm flutter analyze
fvm dart format lib test
```

Add tests per §4.4 and Phase 6 policy tests when A/B/C is known.

---

## 13. Suggested PR breakdown

| PR | Contents |
|----|----------|
| 1 | Domain entitlement types + `GetCurrentEntitlements` + fakes + unit tests |
| 2 | Drift migration + `SubscriptionRepository` + ports + `premium_status` alignment |
| 3 | `AddPlaceUseCase` gate + `DashboardBloc` + paywall modal |
| 4 | `SyncScheduler` + `SyncPendingToGoogleUseCase` + settings toggle visibility + migration |
| 5 | Workmanager register/cancel tied to entitlement + lapse handler |
| 6 | Background permission launch nag |
| 7 | Billing repository + use cases + subscription screen |
| 8 | Auth + registration order + integration |
| 9 | Downgrade + A/B/C places resolution |
| 10 | Restore flow + store checklist doc |

---

## 14. Open decisions (do not guess in code)

Document in ticket before coding:

- Downgrade **A/B/C** (PRD §6).
- Checkout vs registration **A/B** (PRD §3.4).
- Wallet provider(s) and verification (PRD §9.3).
- Subscription API shape (V2 §12).

---

## 15. Traceability

| Document | Role |
|----------|------|
| [PRD.md](./PRD.md) | Business rules |
| [SYSTEM_DESIGN_V2.md](./SYSTEM_DESIGN_V2.md) | Blueprint |
| [SYSTEM_DESIGN.md](./SYSTEM_DESIGN.md) | As-built file map |
| This file | Step-by-step implementation |

---

| Version | Date | Notes |
|---------|------|-------|
| 1.0 | 2026-04-14 | Initial plan |
| 2.0 | 2026-04-14 | Detailed no-brainer expand: anchors, phases, PRs, DoD |
