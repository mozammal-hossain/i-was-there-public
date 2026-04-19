# System design (existing implementation)

This document describes the **current** architecture of the **i_was_there** Flutter app: layers, major components, persistence, integrations, and background behavior. It reflects the codebase as implemented under `lib/`, not a future roadmap.

## 1. Purpose (what the system does)

The app lets users:

- **Define places** (name, address, coordinates) stored locally.
- **Record presence** per place and calendar day—**automatically** (foreground/background location near a place), **manual check-in**, or **manual calendar overrides**.
- **View history** on a calendar (aggregated and per-place views).
- **Optionally sync** “present” days to **Google Calendar** when sync is enabled and the user is signed in with Google.

---

## 2. Architectural style

The project follows **clean architecture** with strict dependency direction:

```
presentation → domain ← data
```

| Layer | Responsibility |
|-------|----------------|
| **Domain** | Pure Dart: entities, repository **interfaces**, use cases. No Flutter, Drift, or HTTP client imports. |
| **Data** | Implements repositories, Drift models/mappers, Google Calendar HTTP client, location/geocoding adapters. |
| **Presentation** | Flutter UI, **flutter_bloc**, GoRouter. Talks to domain **only via use cases** (wired through Blocs and DI). |

**Dependency injection:** `get_it` + `injectable` (`lib/core/di/injection.dart`, generated `injection.config.dart`). Widgets resolve dependencies with `getIt<T>()`; Blocs receive use cases injected at creation.

**Navigation:** `go_router` with centralized paths in `lib/core/router/app_routes.dart`. Onboarding completion is stored in **SharedPreferences**; other app settings and sync metadata live in **Drift** (`Settings` table and related use cases).

---

## 3. High-level system context

```mermaid
flowchart LR
  User([User])
  App[i_was_there app]
  GCal[Google Calendar API]
  GAuth[Google Sign-In]
  FB[Firebase Remote Config]
  Store[App store]

  User --> App
  App --> GCal
  App --> GAuth
  App --> FB
  User --> Store
  App -. store URL .-> Store
```

The app talks to **Google** for OAuth and Calendar over HTTPS; **Firebase** supplies Remote Config (minimum version, store URL). The user may open the **store** when a force update is required.

---

## 4. Container view (major runtime pieces)

| Container | Role |
|-----------|------|
| **Flutter UI + Blocs** | Screens under `lib/presentation/`; state via `flutter_bloc`; routes in `createAppRouter`. |
| **Use cases** | Orchestrate one business action each (`lib/domain/**/use_cases/`). |
| **Repositories (impl)** | Drift-backed storage and external I/O (`lib/data/**/repositories/`). |
| **AppDatabase (Drift)** | SQLite: places, presences, sync records, settings (`lib/data/database/app_database.dart`). |
| **Workmanager** | Periodic background work: location-based presence + dedicated sync (`lib/core/background/background_task.dart`). |
| **Sync pipeline** | `SyncPendingToGoogleUseCase` + `SyncRepository` + `CalendarSyncService` implementation calling Google Calendar REST API. |
| **Startup services** | Firebase init, Remote Config, force-update check, optional pending sync (`main.dart`). |

---

## 5. Domain modules (logical boundaries)

| Area | Main concepts | Typical use cases |
|------|----------------|-------------------|
| **Places** | `Place` entity, `PlaceRepository` | Add/update/remove/get places |
| **Presence** | `Presence`, sources (auto vs manual), `PresenceRepository` | Set/get presence, aggregated month/day, check-in at place, nearby check |
| **Location** | `LocationService`, geocoding | Current location with address, address ↔ coordinates |
| **Settings** | `SettingsRepository` | Calendar sync flag, locale, last sync time (stored in Drift) |
| **Sync** | `SyncRepository`, `CalendarSyncService`, `GoogleAuthService`, `PendingCalendarSyncService` | Pending items, mark synced, Google REST calls, sign-in/out, scheduled “sync if needed” |

Cross-cutting in domain: **`SyncLock`** (serialized sync), **`RecordCheckInResult`** and related presence outcomes for check-in flows.

---

## 6. Data layer and persistence

### 6.1 SQLite (Drift)

Defined in `app_database.dart`:

| Table | Purpose |
|-------|---------|
| **Places** | Place identity, name, address, lat/lng, metadata |
| **Presences** | Key `(placeId, date)` → present/absent, source, timestamps |
| **SyncRecords** | Maps synced presence to Google **event id** (dedupe / delete) |
| **Settings** | Key-value rows (e.g. calendar sync, locale, last sync time) |

Schema version is **1** (migrations live with the database class).

### 6.2 Other storage

- **SharedPreferences:** `onboarding_completed` for first-run gating (router), separate from Drift settings.

### 6.3 External APIs (data implementations)

- **Google Calendar:** HTTP client (`SyncClient` implementing `CalendarSyncService`) uses **Dio** with auth headers from `GoogleAuthService`.
- **Location / geocoding:** Platform services wrapped in the data layer; domain exposes use cases only.

---

## 7. Presentation layer (features)

Features are grouped under `lib/presentation/`:

- **Main shell:** Bottom tabs — Places (`PlacesFeature`), Calendar (`CalendarFeature`), Settings (`SettingsFeature`).
- **Onboarding:** `OnboardingFeature` + `OnboardingBloc`.
- **Places path:** `DashboardBloc`, add/edit place, place check-in, empty state (`NoPlacePage`).
- **Calendar path:** `HistoryBloc` + `HistoryPage`, manual attendance sheets.
- **Settings:** `SettingsBloc` + Google account and sync toggles.
- **Force update:** `ForceUpdatePage` + `ForceUpdateBloc` when Remote Config requires a minimum version.

UI **does not** call repositories directly; it dispatches Bloc events that invoke use cases (see project rules in `.cursor/rules/`).

---

## 8. Sync and background processing

### 8.1 Foreground / app lifecycle

- On startup: **`PendingCalendarSyncService.syncIfNeeded()`** (`SyncScheduler`) runs if calendar sync is enabled and a Google account exists—pushes pending presences to Calendar via `SyncPendingToGoogleUseCase`.
- **Connectivity** listener (`main.dart`): when network returns, `syncIfNeeded()` runs again.

### 8.2 Workmanager (background isolate)

Registered in `registerBackgroundTask()`:

| Task | Approximate frequency | Behavior |
|------|------------------------|----------|
| **Location check** | Periodic (minimum ~15 min on Android) | If premium background flag allows: load places, get position, mark **auto** presence within geofence radius; then attempts sync path similar to foreground. |
| **Dedicated sync** | Periodic (e.g. every 4 hours) | Opens DB and runs pending Google sync. |

Background isolate **cannot** use `getIt`; it constructs `AppDatabase`, repository implementations, `GoogleAuthServiceImpl`, `NetworkModule`-style Dio, `SyncPendingToGoogleUseCase`, etc., explicitly (`background_task.dart`).

### 8.3 Sync use case (conceptual)

```mermaid
sequenceDiagram
  participant UC as SyncPendingToGoogleUseCase
  participant SR as SyncRepository
  participant CS as CalendarSyncService
  UC->>SR: getPendingSyncs()
  loop each pending item
    UC->>CS: createEvent(...)
    CS-->>UC: eventId
    UC->>SR: markSynced(placeId, date, eventId)
  end
```

Pending items are presences that are **present** and **not** yet recorded in `SyncRecords` (see `SyncRepositoryImpl`).

---

## 9. Cross-cutting concerns

| Concern | Implementation |
|---------|----------------|
| **Logging** | Central logger (`core/logging.dart` pattern used across app). |
| **Force update** | `ForceUpdateService` compares app version to Firebase Remote Config `requiredMinimumVersion` / `recommendedMinimumVersion`. |
| **Routing guards** | `GoRouter` `redirect`: force-update route, onboarding vs `MainShell`. |
| **Localization** | ARB + `AppLocalizations`. |
| **Errors** | Repositories/use cases throw or surface failures; presentation shows messages (e.g. settings failures, check-in failures). |

---

## 10. Layer dependency diagram

```mermaid
flowchart TB
  subgraph presentation [Presentation]
    UI[Widgets / Pages]
    Bloc[Blocs]
  end
  subgraph domain [Domain]
    UC[Use cases]
    Ent[Entities]
    RI[Repository interfaces]
  end
  subgraph data [Data]
    Impl[Repository implementations]
    DB[(Drift SQLite)]
    API[Google Calendar HTTP]
    Loc[Location / geocoding]
  end
  UI --> Bloc
  Bloc --> UC
  UC --> RI
  Impl --> RI
  Impl --> DB
  Impl --> API
  Impl --> Loc
```

---

## 11. Key file map

| Concern | Location |
|---------|----------|
| Router and redirects | `lib/core/router/app_router.dart` |
| Route path constants | `lib/core/router/app_routes.dart` |
| DI entry | `lib/core/di/injection.dart`, `injection.config.dart` |
| Database schema | `lib/data/database/app_database.dart` |
| Background tasks | `lib/core/background/background_task.dart` |
| App entry | `lib/main.dart` |

---

## 12. User-facing flow (summary)

For screen-level navigation, see **[USER_FLOW.md](./USER_FLOW.md)**.

---

## 13. Document scope

This file describes the **implemented** system. Deeper product requirements and future work may appear in other docs (e.g. `PRD`, calendar plans); where they diverge, **code wins** for “what runs today.”
