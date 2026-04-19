/// Triggers a Google Calendar sync when pending records exist (domain contract).
abstract class PendingCalendarSyncService {
  Future<void> syncIfNeeded();
}
