/// Minimal paid-identity surface for entitlement resolution (Firebase/email later).
abstract class AuthSessionRepository {
  /// Whether the user completed registration required for the paid path.
  Future<bool> isRegisteredForPaid();
}
