# Product requirements document (PRD)

**Product:** i_was_there  
**Audience:** Product, engineering, compliance, support  
**Scope:** Business model, tiers, permissions, payments, and localization—aligned with `docs/SYSTEM_DESIGN.md` implementation reality where noted.

---

## 1. Vision & goals

Users prove attendance at meaningful places over time. The app records presence locally by default; optional automation and Google Calendar sync are **paid** capabilities in Bangladesh, funded via **local mobile wallets** at **৳10/month**.

**Goals**

- Clear **free** value (local places, presence, calendar/history) without background location.
- Transparent **upgrade** path for users who want background checks + Google Calendar sync.
- Store-compliant disclosures (EN/BN) for location and background behavior.

---

## 2. Personas & tiers

| Tier | Identity | Places | Location | Google Calendar sync | Background work |
|------|-----------|--------|----------|------------------------|-----------------|
| **Free** | Anonymous / local-only allowed | **Hard cap: 2** (see §5) | **Foreground only** | Off (or only if explicitly out of scope for free—**off** per §3) | **No** background location tracking |
| **Paid (৳10/mo, BD)** | Google **or** email registration **required** to purchase/activate | Same product rules as today unless specified otherwise (no new cap stated for paid in Q&A—**default: unlimited places** until product revises) | Foreground + **background** when OS permission granted | **On** when user enables sync and is signed in | **Yes**: background presence checks + sync pipeline as in system design |

**Clarifications from stakeholder answers**

1. **Paid v1 scope:** Background location **and** Google Calendar sync are in scope for the subscription; other premium ideas deferred unless listed in a future roadmap section.
2. **Free feature parity:** Full **manual attendance**, **local history/calendar**, and **in-app notifications** while the app is usable/foreground are in scope for free (no paywall on these for v1).
3. **Free “tracking”:** Presence continues to be written to the **local database** when the user is using the app / **foreground** location is available; **no** automated background location checks for free users.
4. **Place cap:** **Hard cap** for free—cannot exceed two places without upgrading (see §5).
5. **Payments:** **Local mobile wallets** (e.g. bKash, Nagad)—exact providers and flow to be specified in engineering/ops appendix.
6. **Free onboarding:** **Anonymous/local-only** is allowed; no forced account for free tier.
7. **Paid permission UX:** If the user has paid but not granted **background** location, the app **re-checks / re-prompts on every launch** until granted (no “silent” assumption of compliance). Copy should route users to **system app settings** with clear rationale.
8. **Market/pricing:** **৳10/month**, **Bangladesh only** for v1 (no multi-currency).
9. **Downgrade:** See §6—**immediate** loss of paid capabilities on lapse; data/places policy spelled out.
10. **Localization & stores:** **English + Bangla** for paywalls, permission education, and subscription screens; include **Play/App Store** disclosure requirements for background location and data use.

---

## 3. Functional requirements

### 3.1 Places

- **Free:** Maximum **2** places at any time. Attempting to add a **3rd** shows a **modal** explaining the limit and CTA to upgrade (wallet paywall).
- **Paid:** No **2-place** limit unless product later defines a paid cap (default **unlimited**).

### 3.2 Location & presence

- **Free:** Request **foreground** location only; record automatic presence only when policy allows (foreground / in-session rules). Persist to **local DB**.
- **Paid:** After successful subscription and **registration**, enable flows that require **background** location; show **settings** guidance until OS background permission is granted; **re-prompt every cold start** (or equivalent “every launch”) until resolved or subscription ends.

### 3.3 Google Calendar sync

- **Free:** Sync **off** by product definition (implementation may already gate on account/settings—PRD: **must not** imply free users get cloud sync).
- **Paid:** User can enable sync per existing product rules; requires Google sign-in where applicable.

### 3.4 Identity & payments

- **Free:** No Google/email required.
- **Paid:** **Registration** via **Google or email** before or as part of purchase activation (exact order: checkout → account vs account → checkout—engineering detail).
- **Billing:** **৳10/month**, **BD-only**, via **mobile wallet** integration (renewal, receipt, failure states TBD in payments spec).

### 3.5 Paywall surfaces

- **Place limit:** Modal on 3rd place add attempt.
- **Background / sync:** Dedicated education + settings deep-link for paid users missing background permission (**every launch** until granted).

---

## 4. Non-functional requirements

- **Privacy:** Clear EN/BN copy: what is stored locally, what goes to Google, what background location is used for.
- **Reliability:** Subscription state must be **source of truth** for gating background workers and remote sync; handle offline grace periods only if legally/contractually required (default: **strict** gate).
- **Support:** Wallet-specific failure messages and a path to contact support / FAQ.

---

## 5. Hard cap (free) — edge cases

- **Edit/rename:** Allowed for existing two places.
- **Third place:** **Blocked** with upgrade modal; no “soft” overflow.
- **Import/restore:** Must respect the same cap or merge policy (engineering: define if backup restore can temporarily exceed—**default:** enforce cap post-restore with user-driven resolution).

---

## 6. Subscription lifecycle & downgrade

**Stakeholder answer “yes”** is interpreted as adopting a **strict** downgrade posture unless revised:

| Capability | On payment failure / voluntary cancel / expiry |
|------------|-----------------------------------------------|
| Background location | **Stop immediately**; cancel schedules/workers per platform policy. |
| Google Calendar sync | **Stop**; no new outbound sync; local data retained. |
| Place count if **>2** | **Open product decision** (pick one before build): **(A)** Require user to delete down to 2 before continuing core flows; **(B)** Mark extras read-only/hidden until deleted or user resubscribes; **(C)** Auto-archive newest until ≤2. **Recommendation:** **(A)** or **(B)** for transparency—avoid silent data loss. |

Until (A)/(B)/(C) is chosen, engineering should not implement destructive auto-deletes.

---

## 7. Localization & store compliance

- All user-visible strings for **permissions**, **paywalls**, **subscription**, and **wallet errors** in **EN + BN** (ARB / CMS process per app standards).
- **Google Play / App Store:** Background location **just-in-time** rationale; **Data safety** / privacy labels aligned with local+Google data; **video/screenshots** if store requires background location declaration.

---

## 8. Out of scope (v1 unless added later)

- International pricing and non-BD payment methods.
- iOS/Android feature parity exceptions (document per platform if any).
- Web or desktop clients.

---

## 9. Open questions (for product sign-off)

1. **Paid place limit:** Confirm **unlimited** vs a numeric cap for subscribers.
2. **Downgrade >2 places:** Choose **(A), (B), or (C)** in §6.
3. **Wallet UX:** Single provider v1 vs multiple; manual verification MVP vs API.
4. **Email auth:** Provider (Firebase Auth, custom, etc.)—engineering selection with security review.
5. **Grace period:** Any **X-day** continued paid features after failed renewal (default **none**).

---

## 10. Traceability to Q&A

| # | Topic | Decision |
|---|--------|----------|
| 1 | Paid scope | Background + GCal in v1 |
| 2 | Free features | Manual + local calendar/history + in-app notifs when app in use |
| 3 | Free tracking | Foreground/local DB only |
| 4 | Places | Hard cap 2 free |
| 5 | Payments | Local mobile wallets |
| 6 | Free identity | Anonymous/local OK |
| 7 | Permission nag | Re-prompt every launch until background granted (paid) |
| 8 | Price/region | ৳10/mo, Bangladesh only |
| 9 | Downgrade | Strict off for paid features; places policy needs final pick |
| 10 | i18n & stores | EN+BN; disclosures required |

---

*Document version: 1.0 — Created from stakeholder answers to pre-PRD questionnaire.*
