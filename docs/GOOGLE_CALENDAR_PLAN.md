# Google Calendar Integration Plan

> Implementation plan for adding Google Calendar sync to the **I Was There** Flutter app.
> Users sign in with Google, grant Calendar access, and the app writes presence events to their calendar.

---

## Current State

The app already has:

- `google_sign_in` and `googleapis` in `pubspec.yaml` (not wired up)
- A `SyncRecords` table in `lib/data/database/app_database.dart` tracking `(placeId, date) -> eventId`
- Settings UI with sync toggle, connected account (always shows "Not signed in"), and a "Sync Now" button (shows placeholder snackbar)
- Settings domain layer with `calendar_sync_enabled` and `last_sync_time` persisted in SQLite
- Architecture rules in `.cursor/CUSTOM_RULES.md` that prescribe: `SyncState` (DB), `SyncClient` (Google APIs), `SyncScheduler` (trigger timing)

**What's missing:** the entire `domain/sync/` and `data/sync/` layers, Google Sign-In flow, Calendar API calls, and sync orchestration.

---

## Architecture Overview

```mermaid
flowchart TD
    subgraph presentation [Presentation Layer]
        SettingsBloc["SettingsBloc"]
        SyncNowBtn["SettingsSyncNowButton"]
        ConnAcct["SettingsConnectedAccountSection"]
        BgTask["BackgroundTask"]
    end

    subgraph domain [Domain Layer - Pure Dart]
        SignInUC["SignInWithGoogleUseCase"]
        SignOutUC["SignOutGoogleUseCase"]
        GetAcctUC["GetGoogleAccountUseCase"]
        SyncPendingUC["SyncPendingToGoogleUseCase"]
        DeleteEventUC["DeleteCalendarEventUseCase"]
        SyncRepo["SyncRepository (interface)"]
        AuthService["GoogleAuthService (interface)"]
    end

    subgraph data [Data Layer]
        AuthImpl["GoogleAuthServiceImpl"]
        SyncRepoImpl["SyncRepositoryImpl"]
        SyncClient["SyncClient (Calendar API)"]
        SyncScheduler["SyncScheduler"]
        DB["AppDatabase - SyncRecords"]
    end

    SettingsBloc --> SignInUC & SignOutUC & GetAcctUC & SyncPendingUC
    SyncNowBtn -.->|"dispatches event"| SettingsBloc
    ConnAcct -.->|"renders account state"| SettingsBloc

    SignInUC --> AuthService
    SignOutUC --> AuthService
    GetAcctUC --> AuthService
    SyncPendingUC --> SyncRepo & AuthService
    DeleteEventUC --> SyncRepo & AuthService

    AuthService -.->|"implemented by"| AuthImpl
    SyncRepo -.->|"implemented by"| SyncRepoImpl

    SyncRepoImpl --> DB & SyncClient
    SyncClient --> AuthImpl
    SyncScheduler --> SyncPendingUC

    BgTask -.->|"triggers after location check"| SyncScheduler
```

### Data Flow (Sync Cycle)

```
Widget dispatches event (e.g. SyncNow)
  -> SettingsBloc receives event
  -> Bloc calls SyncPendingToGoogleUseCase
  -> Use case calls SyncRepository.getPendingSyncs()
  -> For each pending item:
       -> Use case calls CalendarSyncService.createEvent(...)
       -> Use case calls SyncRepository.markSynced(placeId, date, eventId)
  -> Use case calls SettingsRepository.setLastSyncTime(now)
  -> Bloc emits updated state (lastSyncTime, isSyncing=false)
  -> Widget rebuilds
```

---

## Phase 1: Google Sign-In (Auth Layer)

**Goal:** Let users sign in with Google and grant Calendar API access.

### Domain (`lib/domain/sync/`)

**`entities/google_account_info.dart`** -- Pure Dart entity:

```dart
class GoogleAccountInfo {
  const GoogleAccountInfo({
    required this.displayName,
    required this.email,
  });

  final String? displayName;
  final String email;
}
```

**`google_auth_service.dart`** -- Abstract interface:

```dart
abstract class GoogleAuthService {
  /// Triggers interactive Google Sign-In with Calendar scope.
  /// Returns account info on success, null if user cancelled.
  Future<GoogleAccountInfo?> signIn();

  /// Signs out and revokes Calendar access.
  Future<void> signOut();

  /// Returns the currently signed-in account (silent/cached check).
  /// Returns null if not signed in.
  Future<GoogleAccountInfo?> getCurrentAccount();

  /// Returns auth headers for authenticated HTTP requests to Google APIs.
  /// Throws if not signed in.
  Future<Map<String, String>> getAuthHeaders();
}
```

### Data (`lib/data/sync/`)

**`google_auth_service_impl.dart`** -- Implementation using `google_sign_in`:

- Scopes: `CalendarApi.calendarScope` from `googleapis`
- `signIn()`: calls `GoogleSignIn.signIn()`, maps to `GoogleAccountInfo` entity
- `signOut()`: calls `GoogleSignIn.signOut()`
- `getCurrentAccount()`: checks `GoogleSignIn.currentUser`, falls back to `signInSilently()`
- `getAuthHeaders()`: calls `currentUser.authHeaders` for OAuth access token
- Registered as `@LazySingleton(as: GoogleAuthService)` in DI

### Use Cases (`lib/domain/sync/use_cases/`)

| Use Case | Responsibility |
|----------|----------------|
| `SignInWithGoogleUseCase` | Calls `GoogleAuthService.signIn()` |
| `SignOutGoogleUseCase` | Calls `GoogleAuthService.signOut()` |
| `GetGoogleAccountUseCase` | Calls `GoogleAuthService.getCurrentAccount()` |

Each is `@injectable` and takes `GoogleAuthService` via constructor.

### Files to Create

```
lib/domain/sync/
  entities/
    google_account_info.dart
  google_auth_service.dart
  use_cases/
    sign_in_with_google_use_case.dart
    sign_out_google_use_case.dart
    get_google_account_use_case.dart

lib/data/sync/
  google_auth_service_impl.dart
```

---

## Phase 2: Sync Domain and Data Layer

**Goal:** CRUD for SyncRecords and Google Calendar API operations.

### Domain (`lib/domain/sync/`)

**`repositories/sync_repository.dart`** -- Interface:

```dart
abstract class SyncRepository {
  /// Returns presences that are marked present but not yet synced to Google Calendar.
  Future<List<PendingSyncItem>> getPendingSyncs();

  /// Records that a presence was synced, storing the Google Calendar event ID.
  Future<void> markSynced(String placeId, DateTime date, String eventId);

  /// Returns the Google Calendar event ID for a synced presence, or null.
  Future<String?> getEventId(String placeId, DateTime date);

  /// Removes the sync record (after deleting the calendar event).
  Future<void> removeSyncRecord(String placeId, DateTime date);
}
```

**`entities/pending_sync_item.dart`** -- Pure Dart:

```dart
class PendingSyncItem {
  const PendingSyncItem({
    required this.placeId,
    required this.placeName,
    required this.date,
    this.firstDetectedAt,
  });

  final String placeId;
  final String placeName;
  final DateTime date;
  final DateTime? firstDetectedAt;
}
```

**`calendar_sync_service.dart`** -- Domain-level interface (keeps domain free of `googleapis`):

```dart
abstract class CalendarSyncService {
  /// Creates a calendar event. Returns the event ID.
  Future<String> createEvent({
    required String placeName,
    required DateTime date,
    DateTime? firstDetectedAt,
  });

  /// Deletes a calendar event by its ID.
  Future<void> deleteEvent(String eventId);
}
```

### Data (`lib/data/sync/`)

**`repositories/sync_repository_impl.dart`** -- Drift queries:

- `getPendingSyncs()`: JOIN `Presences` (where `isPresent = true`) with `Places` (for name) LEFT JOIN `SyncRecords` -- rows where SyncRecords is NULL are pending.
- `markSynced()`: INSERT into `SyncRecords` with `eventId` and `syncedAt = now`.
- `getEventId()`: SELECT from `SyncRecords` by `(placeId, date)`.
- `removeSyncRecord()`: DELETE from `SyncRecords` by `(placeId, date)`.
- Registered as `@LazySingleton(as: SyncRepository)`.

**`sync_client.dart`** -- Implements `CalendarSyncService`, wraps `googleapis` `CalendarApi`:

- `createEvent()`: Builds a `CalendarApi.Event` with:
  - Summary: `"Present at [placeName]"`
  - Start: `firstDetectedAt` or `date` at 12:00 local
  - End: start + 1 hour
  - Inserts into `"primary"` calendar
  - Returns `event.id`
- `deleteEvent()`: Calls `CalendarApi.events.delete("primary", eventId)`
- Uses `GoogleAuthService.getAuthHeaders()` to build an authenticated `http.Client`
- Registered as `@LazySingleton(as: CalendarSyncService)`.

### Use Cases (`lib/domain/sync/use_cases/`)

**`sync_pending_to_google_use_case.dart`**:

```dart
@injectable
class SyncPendingToGoogleUseCase {
  SyncPendingToGoogleUseCase(
    this._syncRepository,
    this._calendarSyncService,
    this._settingsRepository,
  );

  final SyncRepository _syncRepository;
  final CalendarSyncService _calendarSyncService;
  final SettingsRepository _settingsRepository;

  Future<void> call() async {
    final pending = await _syncRepository.getPendingSyncs();
    for (final item in pending) {
      final eventId = await _calendarSyncService.createEvent(
        placeName: item.placeName,
        date: item.date,
        firstDetectedAt: item.firstDetectedAt,
      );
      await _syncRepository.markSynced(item.placeId, item.date, eventId);
    }
    await _settingsRepository.setLastSyncTime(DateTime.now());
  }
}
```

**`delete_calendar_event_use_case.dart`**:

```dart
@injectable
class DeleteCalendarEventUseCase {
  DeleteCalendarEventUseCase(this._syncRepository, this._calendarSyncService);

  final SyncRepository _syncRepository;
  final CalendarSyncService _calendarSyncService;

  Future<void> call(String placeId, DateTime date) async {
    final eventId = await _syncRepository.getEventId(placeId, date);
    if (eventId != null) {
      await _calendarSyncService.deleteEvent(eventId);
      await _syncRepository.removeSyncRecord(placeId, date);
    }
  }
}
```

### Files to Create

```
lib/domain/sync/
  entities/
    pending_sync_item.dart
  repositories/
    sync_repository.dart
  calendar_sync_service.dart
  use_cases/
    sync_pending_to_google_use_case.dart
    delete_calendar_event_use_case.dart

lib/data/sync/
  repositories/
    sync_repository_impl.dart
  sync_client.dart
```

---

## Phase 3: SyncScheduler

**Goal:** Orchestrate *when* sync runs.

### Implementation (`lib/data/sync/sync_scheduler.dart`)

```dart
@lazySingleton
class SyncScheduler {
  SyncScheduler(
    this._settingsRepository,
    this._googleAuthService,
    this._syncPendingToGoogle,
  );

  final SettingsRepository _settingsRepository;
  final GoogleAuthService _googleAuthService;
  final SyncPendingToGoogleUseCase _syncPendingToGoogle;

  Future<void> syncIfNeeded() async {
    final enabled = await _settingsRepository.getCalendarSyncEnabled();
    if (!enabled) return;

    final account = await _googleAuthService.getCurrentAccount();
    if (account == null) return;

    await _syncPendingToGoogle.call();
  }
}
```

### Trigger Points

| Trigger | Location | Notes |
|---------|----------|-------|
| After background location check | `lib/core/background/background_task.dart` | Call `syncIfNeeded()` after the presence update loop. Background isolate creates its own instances (same pattern as existing repo instantiation). |
| On app open | `lib/main.dart` | Call `getIt<SyncScheduler>().syncIfNeeded()` after DI initialization. |
| When connectivity resumes | `lib/main.dart` or a dedicated listener | Listen to `connectivity_plus` stream; on `ConnectivityResult != none`, call `syncIfNeeded()`. |

### Background Isolate Consideration

The background task runs in a separate isolate and cannot use the main isolate's `getIt`. It must instantiate dependencies manually:

```dart
// In background_task.dart, after presence updates:
final syncRepo = SyncRepositoryImpl(db);
final authService = GoogleAuthServiceImpl();
final syncClient = SyncClient(authService);
final settingsRepo = SettingsRepositoryImpl(db);
final syncUseCase = SyncPendingToGoogleUseCase(syncRepo, syncClient, settingsRepo);
final scheduler = SyncScheduler(settingsRepo, authService, syncUseCase);
await scheduler.syncIfNeeded();
```

### File to Create

```
lib/data/sync/
  sync_scheduler.dart
```

---

## Phase 4: Update Presentation Layer

### Settings Bloc Changes

**File:** `lib/presentation/settings/bloc/settings_bloc.dart`

New events (`settings_event.dart`):

```dart
class SettingsGoogleSignInRequested extends SettingsEvent {}
class SettingsGoogleSignOutRequested extends SettingsEvent {}
class SettingsSyncNowRequested extends SettingsEvent {}
class SettingsAccountLoadRequested extends SettingsEvent {}
```

New state fields (`settings_state.dart`):

```dart
class SettingsState {
  // ... existing fields ...
  final String? googleDisplayName;
  final String? googleEmail;
  final bool isSyncing;
  final String? signInError;
}
```

New Bloc dependencies:

```dart
SettingsBloc({
  // ... existing use cases ...
  required SignInWithGoogleUseCase signInWithGoogle,
  required SignOutGoogleUseCase signOutGoogle,
  required GetGoogleAccountUseCase getGoogleAccount,
  required SyncPendingToGoogleUseCase syncPendingToGoogle,
  required SetLastSyncTimeUseCase setLastSyncTime,
});
```

#### Sign-In Flow

1. User taps sync toggle ON (or "Change" button on connected account)
2. Bloc handles `SettingsGoogleSignInRequested`
3. Bloc calls `SignInWithGoogleUseCase`
4. On success: emit state with `googleDisplayName`, `googleEmail`, enable sync via `SetCalendarSyncEnabledUseCase`
5. On failure/cancel: emit error state, revert toggle to OFF

#### Sign-Out Flow

1. User taps sign out (or toggles sync OFF)
2. Bloc handles `SettingsGoogleSignOutRequested`
3. Bloc calls `SignOutGoogleUseCase`
4. Emit state with `googleDisplayName = null`, `googleEmail = null`

#### Sync Now Flow

1. User taps "Sync Now"
2. Bloc handles `SettingsSyncNowRequested`
3. Emit `isSyncing = true`
4. Bloc calls `SyncPendingToGoogleUseCase`
5. On success: emit updated `lastSyncTime`, `isSyncing = false`
6. On failure: emit error, `isSyncing = false`

#### Account Load on Init

On `SettingsLoadRequested`, also dispatch `SettingsAccountLoadRequested` to check for an existing cached Google account via `GetGoogleAccountUseCase`. This pre-fills the connected account section without requiring re-sign-in.

### Widget Changes

**`SettingsConnectedAccountSection`** (`lib/presentation/settings/widgets/`):

- Currently receives `displayName` and `email` but `SettingsPage` never passes them
- Update `SettingsPage` to pass `state.googleDisplayName` and `state.googleEmail` from Bloc state
- "Change" button dispatches `SettingsGoogleSignInRequested` (re-sign-in)

**`SettingsSyncNowButton`** (`lib/presentation/settings/widgets/`):

- Currently shows a placeholder snackbar
- Change to dispatch `SettingsSyncNowRequested` event
- Show a loading spinner when `state.isSyncing == true`
- Disable button when not signed in or already syncing

**`SettingsSyncSection`** (`lib/presentation/settings/widgets/`):

- When toggling ON: if not signed in, trigger Google Sign-In first
- When toggling OFF: optionally sign out (or just disable sync without sign-out)

**`SettingsFeature`** (`lib/presentation/settings_feature.dart`):

- Pass new use cases to `SettingsBloc` constructor via `getIt<T>()`

### Manual Attendance Integration

**File:** `lib/presentation/manual_attendance/bloc/manual_attendance_bloc.dart`

When the user marks "not present" for a `(placeId, date)`:
- Check if sync is enabled (via `GetCalendarSyncEnabledUseCase`)
- If enabled, call `DeleteCalendarEventUseCase(placeId, date)`
- This deletes the corresponding Google Calendar event and removes the sync record

When the user marks "present" manually:
- The next sync cycle will pick it up as a pending sync item

### Files to Modify

```
lib/presentation/settings/bloc/settings_bloc.dart
lib/presentation/settings/bloc/settings_event.dart
lib/presentation/settings/bloc/settings_state.dart
lib/presentation/settings/settings_page.dart
lib/presentation/settings/widgets/settings_connected_account_section.dart
lib/presentation/settings/widgets/settings_sync_now_button.dart
lib/presentation/settings/widgets/settings_sync_section.dart
lib/presentation/settings_feature.dart
lib/presentation/manual_attendance/bloc/manual_attendance_bloc.dart
lib/core/background/background_task.dart
lib/core/di/app_module.dart
lib/main.dart
```

After modifying DI registrations, regenerate:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

---

## Phase 5: Android / Google Cloud Configuration

These are one-time setup steps (not code changes):

### 1. Google Cloud Console

- Go to [Google Cloud Console](https://console.cloud.google.com/)
- Select the Firebase project (or create one linked to your Firebase project)
- Enable the **Google Calendar API** under "APIs & Services > Library"
- Go to "APIs & Services > Credentials"
- Create an **OAuth 2.0 Client ID** for Android:
  - Package name: `com.iwasthere.app`
  - SHA-1 fingerprint: obtain via `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android` (debug) or your release keystore
- Go to "APIs & Services > OAuth consent screen"
  - Add the scope: `https://www.googleapis.com/auth/calendar`
  - For testing: add test users (your Google account)

### 2. `google-services.json`

- Ensure the Firebase project is linked to the same Google Cloud project
- Download the updated `google-services.json` from Firebase Console
- Place it at `android/app/google-services.json`

### 3. No Manifest Changes Needed

The `google_sign_in` Flutter plugin handles OAuth automatically via `google-services.json`. No additional Android manifest entries are required.

---

## File Summary

### New Files (14 files)

| Path | Purpose |
|------|---------|
| `lib/domain/sync/entities/google_account_info.dart` | Pure Dart entity for signed-in Google account |
| `lib/domain/sync/entities/pending_sync_item.dart` | Pure Dart entity for unsynced presence |
| `lib/domain/sync/google_auth_service.dart` | Abstract interface for Google Sign-In |
| `lib/domain/sync/calendar_sync_service.dart` | Abstract interface for Calendar event CRUD |
| `lib/domain/sync/repositories/sync_repository.dart` | Abstract interface for SyncRecords DB ops |
| `lib/domain/sync/use_cases/sign_in_with_google_use_case.dart` | Use case: trigger Google Sign-In |
| `lib/domain/sync/use_cases/sign_out_google_use_case.dart` | Use case: sign out of Google |
| `lib/domain/sync/use_cases/get_google_account_use_case.dart` | Use case: get cached account info |
| `lib/domain/sync/use_cases/sync_pending_to_google_use_case.dart` | Use case: sync all pending presences |
| `lib/domain/sync/use_cases/delete_calendar_event_use_case.dart` | Use case: delete a calendar event |
| `lib/data/sync/google_auth_service_impl.dart` | google_sign_in implementation |
| `lib/data/sync/sync_client.dart` | googleapis CalendarApi wrapper, implements CalendarSyncService |
| `lib/data/sync/repositories/sync_repository_impl.dart` | Drift queries on SyncRecords |
| `lib/data/sync/sync_scheduler.dart` | Orchestrates when to trigger sync |

### Modified Files (12 files)

| Path | Change |
|------|--------|
| `lib/presentation/settings/bloc/settings_bloc.dart` | Add sign-in, sign-out, sync-now, account-load handlers |
| `lib/presentation/settings/bloc/settings_event.dart` | Add 4 new events |
| `lib/presentation/settings/bloc/settings_state.dart` | Add googleDisplayName, googleEmail, isSyncing, signInError |
| `lib/presentation/settings/settings_page.dart` | Pass account info to connected account widget |
| `lib/presentation/settings/widgets/settings_connected_account_section.dart` | Wire real account data, sign-in/change actions |
| `lib/presentation/settings/widgets/settings_sync_now_button.dart` | Dispatch event, show loading state |
| `lib/presentation/settings/widgets/settings_sync_section.dart` | Trigger sign-in when toggling ON |
| `lib/presentation/settings_feature.dart` | Pass new use cases to SettingsBloc |
| `lib/presentation/manual_attendance/bloc/manual_attendance_bloc.dart` | Call DeleteCalendarEventUseCase on "not present" |
| `lib/core/background/background_task.dart` | Add sync trigger after presence updates |
| `lib/core/di/app_module.dart` | Register new singletons (if needed beyond @injectable) |
| `lib/main.dart` | Add startup sync, connectivity listener |

---

## Execution Order

1. **Phase 1** (Auth) and **Phase 5** (Cloud config) can be done in parallel
2. **Phase 2** (Sync layer) depends on Phase 1
3. **Phase 3** (Scheduler) depends on Phase 2
4. **Phase 4** (Presentation) depends on Phases 1-3
5. After all phases: run `fvm dart run build_runner build --delete-conflicting-outputs` to regenerate DI config

---

## Testing Strategy

| Layer | What to Test | How |
|-------|-------------|-----|
| Domain use cases | Sync logic, sign-in/out orchestration | Unit tests with mock `GoogleAuthService`, `SyncRepository`, `CalendarSyncService` |
| Data repositories | Drift queries against SyncRecords | Unit tests with in-memory Drift database |
| SyncClient | Calendar API calls | Unit tests with mock HTTP client |
| SyncScheduler | Trigger conditions (enabled + signed in) | Unit tests with mocks |
| SettingsBloc | All event/state transitions | Bloc tests with `blocTest()` and mock use cases |
| Integration | Full sign-in -> sync -> verify calendar event | Integration tests with fake `GoogleAuthService` and `CalendarSyncService` |
