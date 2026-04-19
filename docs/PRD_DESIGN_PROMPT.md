# i_was_there — Compressed PRD Prompt (for AI design)

Use this as a direct prompt for AI product/design generation.

---

## Prompt

You are a senior product + UX designer. Design the app flow and key screens for **i_was_there** using the requirements below. Optimize for clarity, trust, and conversion from free to paid while staying privacy-compliant.

### Product
- App name: `i_was_there`
- Core value: users prove attendance at meaningful places over time.
- Default behavior: attendance data is local-first.
- Market: Bangladesh only (v1).
- Pricing: paid plan is `৳10/month`.

### User tiers
- **Free**
  - Anonymous/local-only allowed (no forced account).
  - Hard cap: max 2 places.
  - Foreground location only.
  - No background location tracking.
  - No Google Calendar sync.
  - Still gets manual attendance, local history/calendar, and in-app notifications while app is in use.
- **Paid**
  - Registration required (Google or email) to purchase/activate.
  - No 2-place cap (treat as unlimited unless changed later).
  - Foreground + background location (when OS permission granted).
  - Google Calendar sync available when enabled.
  - Background checks + sync pipeline are paid capabilities.

### Critical behavior rules
- Free user adding a 3rd place must be blocked with upgrade modal/paywall.
- Paid user without background permission must be re-prompted on **every launch** until permission is granted or subscription ends.
- Downgrade/expiry/cancel/payment failure:
  - Stop background location immediately.
  - Stop Google Calendar sync immediately (local data kept).
  - If user has >2 places after downgrade, do **not** auto-delete silently. Design a transparent resolution UX.

### Payments + billing
- Payment methods: local mobile wallets (e.g., bKash, Nagad).
- Bangladesh currency only in v1.
- Include clear payment failure and recovery messaging.

### Compliance + localization
- All subscription/paywall/permission/error content must be in English + Bangla.
- Include store-compliant background location rationale and privacy disclosures.
- Copy must clearly explain:
  - what stays local,
  - what may sync to Google,
  - why background location is needed for paid automation.

### Design objectives
- Make free value obvious without confusion.
- Make paid benefits explicit (background automation + Google Calendar sync).
- Keep permission requests contextual and trust-building.
- Make upgrade moments natural (especially at 3rd place attempt).
- Minimize surprise at downgrade.

### Required deliverables
Provide:
1. End-to-end user flows (Free onboarding, upgrade, paid permission grant, downgrade).
2. Screen list with purpose for each screen.
3. Wireframe-level structure for each key screen.
4. Paywall content blocks (headline, value bullets, CTA labels, fallback/error text).
5. Permission education copy (EN + simple BN placeholders).
6. Downgrade UX options for users with >2 places (non-destructive).
7. State matrix: Free vs Paid vs Paid-without-background-permission vs Expired.

### Open decisions (flag in output)
- Confirm paid place limit: unlimited vs fixed cap.
- Final downgrade policy for users with >2 places (enforce delete, lock extras, or archive).
- Wallet integration strategy: single provider vs multiple in v1.

Return output in a practical format that a product designer + Flutter team can execute immediately.

