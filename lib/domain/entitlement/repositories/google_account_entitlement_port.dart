/// Whether a Google account is connected for Calendar APIs (implemented in data).
abstract class GoogleAccountEntitlementPort {
  Future<bool> hasGoogleAccountForCalendar();
}
