# User flow (current implementation)

This document describes how users move through the **i_was_there** app as wired in `createAppRouter` (`lib/core/router/app_router.dart`), `MainShell`, and feature entry files.

## 1. Cold start (before any screen)

- App initializes Firebase, remote config, dependency injection, locale, and runs a **force update** check (`ForceUpdateService`).
- **Pending Google Calendar sync** may run on startup (`PendingCalendarSyncService.syncIfNeeded()`).
- The router reads **onboarding completion** from `SharedPreferences` (key `onboarding_completed`).

## 2. Global gates (redirects)

| Condition | Destination |
|-----------|-------------|
| **Force update required** | `/force-update` — full-screen; user is expected to open the store (no in-app skip). |
| **Onboarding not completed** | `/onboarding` — other routes redirect here. |
| **Onboarding completed** and URL is `/onboarding` | Redirect to `/` (main app). |

## 3. Onboarding (`/onboarding`)

- **Step 0 — “Why”** (`OnboardingWhyScreen`).
- **Step 1 — “How”** (`OnboardingHowScreen`). The onboarding Bloc also reads/sets **calendar sync** preference.
- On completion: onboarding is **persisted**, the notifier updates, and navigation uses **`context.go(AppRoutes.root)`** to the main shell.

## 4. Main app (`/` — `MainShell`)

Bottom navigation with three tabs:

1. **Places** → `PlacesFeature`
2. **Calendar** → `CalendarFeature`
3. **Settings** → `SettingsFeature`

## 5. Places tab

**Empty vs. populated**

- **No places** → `NoPlacePage` (empty state + action to add the first place).
- **Has places** → `DashboardPage`: list of tracked places, weekly presence indicators, **FAB** to add a place, **manual attendance** (modal bottom sheet). The dashboard hides its own bottom nav (`placesOnlyNav: true`); the shell tabs remain the primary navigation.

**Stack routes (pushed on top of Places)**

| Route | Behavior |
|-------|----------|
| `/places/add` | `AddPlaceFlowPage` → `AddEditPlacePage`. Save notifies `DashboardBloc` to reload. |
| `/places/check-in/:id` | `PlaceCheckInPage`. Success **pops** and refreshes the dashboard. **Edit place** pushes `/places/edit/:id`. |
| `/places/edit/:id` | `AddEditPlacePage`. Save issues `DashboardUpdateRequested`. |

`PlacesGreetingLifecycle` and `PlacesGreetingDialogListener` wrap the Places body for greeting/dialog UX without changing the routes above.

## 6. Calendar tab

- `HistoryPage` with `HistoryBloc`: **month** navigation, **aggregated** presence by day, optional **per-place** filter, **day** selection and day-details UI (including bottom sheet flows in `CalendarFeature`).
- **Manual attendance** can be opened from the calendar to override presence for a day; after apply, history reloads similarly to the Places manual flow.

## 7. Settings tab

- `SettingsPage` with `SettingsBloc`: **Google Calendar sync** toggle, **Google sign-in/out**, account display, **last sync**, and **sync pending** to Google when applicable.

## 8. Diagram (high level)

```mermaid
flowchart TD
  Start[App launch] --> ForceCheck{Force update?}
  ForceCheck -->|Yes| ForcePage[Force update screen]
  ForceCheck -->|No| OnboardCheck{Onboarding done?}
  OnboardCheck -->|No| Onboard[Onboarding: Why → How]
  Onboard --> Main[Main shell /]
  OnboardCheck -->|Yes| Main
  Main --> Places[Places tab]
  Main --> Cal[Calendar tab]
  Main --> Set[Settings tab]
  Places --> NoPlace{Any places?}
  NoPlace -->|No| Empty[No place empty state → add]
  NoPlace -->|Yes| Dash[Dashboard list + check-in / manual]
  Dash --> AddPush["/places/add"]
  Dash --> CheckPush["/places/check-in/:id"]
  CheckPush --> EditPush["/places/edit/:id"]
```

## 9. Related code

- Route paths: `lib/core/router/app_routes.dart`
- Router and redirects: `lib/core/router/app_router.dart`
- Main shell: `lib/presentation/main_shell.dart`
