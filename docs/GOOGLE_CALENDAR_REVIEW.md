# Google Calendar Sync -- Implementation Review

> Review of the current Google Calendar sync implementation in the **I Was There** Flutter app.
> Covers bugs, missing use cases, and improvement opportunities.

---

## Architecture Overview

```mermaid
flowchart TB
  subgraph presentation [Presentation Layer]
    SettingsBloc --> SettingsPage
  end
  subgraph domain [Domain Layer]
    SyncPendingUC[SyncPendingToGoogleUseCase]
    DeleteEventUC[DeleteCalendarEventUseCase]
    SignInUC[SignInWithGoogleUseCase]
    SignOutUC[SignOutGoogleUseCase]
    GetAccountUC[GetGoogleAccountUseCase]
    CalendarSyncService
    GoogleAuthService
    SyncRepository
  end
  subgraph data [Data Layer]
    SyncClient --> CalendarSyncService
    GoogleAuthServiceImpl --> GoogleAuthService
    SyncRepositoryImpl --> SyncRepository
    SyncScheduler
  end
  subgraph infra [Infrastructure]
    GoogleCalendarAPI[Google Calendar API]
    DriftDB[Drift SQLite]
    BackgroundTask[WorkManager Background Task]
  end

  SettingsBloc --> SyncPendingUC
  SettingsBloc --> SignInUC
  SettingsBloc --> SignOutUC
  SettingsBloc --> GetAccountUC
  SyncPendingUC --> CalendarSyncService
  SyncPendingUC --> SyncRepository
  DeleteEventUC --> CalendarSyncService
  DeleteEventUC --> SyncRepository
  SyncClient --> GoogleCalendarAPI
  SyncRepositoryImpl --> DriftDB
  BackgroundTask --> SyncPendingUC
  SyncScheduler --> SyncPendingUC
```

---

## Bugs

### B1. `SettingsState.copyWith` cannot clear nullable fields

**File:** `lib/presentation/settings/bloc/settings_state.dart`

The `copyWith` method uses `??` for nullable fields:

```dart
googleDisplayName: googleDisplayName ?? this.googleDisplayName,
googleEmail: googleEmail ?? this.googleEmail,
```

When `_onSignOut` emits `state.copyWith(googleDisplayName: null, googleEmail: null)`, the values are **never actually cleared** -- the old values persist. The UI will still show the signed-in account after sign-out.

**Fix:** Use a sentinel pattern (e.g. `Optional<String?>` wrapper or a separate `clearGoogleAccount` flag) to distinguish "not provided" from "explicitly null".

---

### B2. HTTP client leak in `_AuthenticatedHttpClient`

**File:** `lib/data/sync/sync_client.dart`

`_AuthenticatedHttpClient.send()` creates a new `http.Client()` on every request but never closes it:

```dart
Future<http.StreamedResponse> send(http.BaseRequest request) {
  request.headers.addAll(_headers);
  return http.Client().send(request);  // leaked on every call
}
```

**Fix:** Store the inner client as a field, or pass a shared client instance in. Close it when the authenticated client is no longer needed.

---

### B3. Connectivity listener type mismatch

**File:** `lib/main.dart` (line 77)

`connectivity_plus ^7.0.0` returns `Stream<List<ConnectivityResult>>`, but the code compares against a single enum value:

```dart
Connectivity().onConnectivityChanged.listen((result) {
  if (result != ConnectivityResult.none) {  // List != enum -- always true
```

This means sync fires on **every** connectivity change event, including when going offline.

**Fix:** Use `!result.every((r) => r == ConnectivityResult.none)` or `result.any((r) => r != ConnectivityResult.none)`.

---

### B4. Background isolate auth will always fail

**File:** `lib/core/background/background_task.dart`

`_syncIfNeeded` creates a fresh `GoogleAuthServiceImpl()` in a background Workmanager isolate. Since `google_sign_in` requires the main isolate and `_currentAccount` starts as null, `getCurrentAccount()` via `attemptLightweightAuthentication()` will almost certainly fail or return null in a background isolate. The background sync is effectively dead code.

**Fix:** Either:

- (a) Store an OAuth refresh token in the database and use it directly in the background isolate, or
- (b) Remove background sync entirely and rely only on foreground triggers (app open + connectivity change).

---

## Missing Use Cases

### M1. No calendar event deletion when presence is toggled off

`DeleteCalendarEventUseCase` exists and is registered in DI, but **it is never called anywhere** in the presentation layer. When a user manually un-marks a presence, the calendar event remains orphaned in their Google Calendar.

**Wire it:** Call `DeleteCalendarEventUseCase` from the presence toggle-off flow (e.g. from `SetPresenceUseCase` or a new orchestrating use case) when `isPresent` changes from `true` to `false` and a sync record exists.

---

### M2. No calendar event update on place rename

If the place name changes after an event has been synced, the calendar event retains the old name. There is no `updateEvent` method on `CalendarSyncService`.

**Add:** `Future<void> updateEvent(String eventId, {String? summary, DateTime? start})` to `CalendarSyncService`, and a corresponding `UpdateCalendarEventUseCase`.

---

### M3. No sync-record cleanup on sign-out

When the user signs out or switches Google accounts, `SyncRecords` still references event IDs from the old account's calendar. If the user signs in with a different account and a place is toggled off, `deleteEvent` will fail because the event ID belongs to the old calendar.

**Fix:** Clear the `SyncRecords` table on sign-out, or tag records with the Google account email and filter accordingly.

---

### M4. No handling of "presence un-marked after sync"

If auto-detection sets `isPresent = true`, the item gets synced, then the user manually flips it to `false`, there is no mechanism to delete the calendar event. The `getPendingSyncs` query only looks for `isPresent = true AND eventId IS NULL` -- it never detects items that need deletion.

This is closely related to M1; both require a "pending deletion" mechanism.

---

### M5. No duplicate event prevention (idempotency)

If the app crashes after `calendarSyncService.createEvent()` succeeds but before `syncRepository.markSynced()`, the next sync cycle will create a **duplicate** event.

**Fix:** Use Google Calendar's `Event.id` field (set before insertion) with a deterministic value like `iwt-{placeId}-{date-yyyyMMdd}`. If the event already exists, the insert will fail predictably and can be handled.

---

## Improvements

### I1. Per-item error handling in sync loop

**File:** `lib/domain/sync/use_cases/sync_pending_to_google_use_case.dart`

Currently, if one item fails the entire loop throws and all subsequent items are skipped:

```dart
for (final item in pending) {
  final eventId = await _calendarSyncService.createEvent(...);
  await _syncRepository.markSynced(item.placeId, item.date, eventId);
}
```

**Fix:** Wrap each iteration in a try/catch, accumulate failures, and continue with remaining items. Optionally implement a `retryCount` column in `SyncRecords` with exponential backoff for failed items.

---

### I2. Add timezone to calendar events

**File:** `lib/data/sync/sync_client.dart`

Events are created with `EventDateTime(dateTime: eventStart)` but no `timeZone` field. This can cause events to appear at wrong times for users in different timezones.

**Fix:** Include the timezone, e.g. `EventDateTime(dateTime: eventStart, timeZone: 'America/New_York')`. Resolve the timezone from the device locale or, ideally, from the place's geographic coordinates.

---

### I3. Add event location and description

Events are created with only a `summary` field (`"Present at $placeName"`). Adding more metadata would make them more useful:

- `location`: the place address (already available in the `Places` table but not passed through `PendingSyncItem`)
- `description`: "Automatically logged by I Was There"

This requires extending `PendingSyncItem` to include `placeAddress` and updating the `getPendingSyncs` query accordingly.

---

### I4. Sync progress reporting

The BLoC only tracks `isSyncing: bool`. For a better user experience, consider reporting:

- Total pending count before sync starts
- Current progress (e.g. "3 of 10")
- Per-item error details

This would require the use case to accept a progress callback or return a stream.

---

### I5. Rate limiting / batching

Google Calendar API has per-user quotas. If a user has many unsynced items (e.g. 100+), rapid sequential inserts could hit rate limits. Consider adding a small delay between requests or using the Google Calendar batch API.

---

### I6. Test coverage

Current tests only cover widget rendering (3 tests). Missing coverage:

- Unit tests for `SyncPendingToGoogleUseCase` (happy path, partial failure, empty list)
- Unit tests for `DeleteCalendarEventUseCase`
- Unit tests for `SyncScheduler`
- Unit tests for `SettingsBloc` sync events (`_onSyncNow`, `_onSignIn`, `_onSignOut`)
- Integration test for `SyncRepositoryImpl` Drift queries

---

### I7. Concurrency guard on `SyncScheduler`

**File:** `lib/data/sync/sync_scheduler.dart`

If `syncIfNeeded()` is called twice concurrently (e.g. app launch + connectivity change firing simultaneously), two sync cycles could run in parallel, potentially creating duplicate events.

**Fix:** Add a `Completer`-based lock or a simple `_isSyncing` boolean guard:

```dart
bool _isSyncing = false;

Future<void> syncIfNeeded() async {
  if (_isSyncing) return;
  _isSyncing = true;
  try {
    // ... existing logic ...
  } finally {
    _isSyncing = false;
  }
}
```

---

## Priority Order

**Critical**

- B1 -- `copyWith` can't clear account on sign-out (Small effort)
- B3 -- Connectivity listener always fires sync (Small effort)
- B4 -- Background sync is dead code (Medium effort)

**High**

- M1 -- Delete events when presence toggled off (Medium effort)
- M5 -- Duplicate event prevention / idempotency (Medium effort)
- I1 -- Per-item error handling in sync loop (Small effort)
- I7 -- Concurrency guard on SyncScheduler (Small effort)

**Medium**

- B2 -- HTTP client leak (Small effort)
- M3 -- Clear sync records on sign-out (Small effort)
- I2 -- Timezone on calendar events (Small effort)
- I3 -- Event location and description (Small effort)

**Low**

- M2 -- Update events on place rename (Medium effort)
- I4 -- Sync progress reporting (Medium effort)
- I5 -- Rate limiting (Small effort)
- I6 -- Comprehensive test coverage (Large effort)
