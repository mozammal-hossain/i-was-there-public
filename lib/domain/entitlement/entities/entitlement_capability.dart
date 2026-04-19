/// Derived gates for product features — computed in one place ([computeEntitlements]).
class EntitlementCapability {
  const EntitlementCapability({
    required this.canAddPlace,
    required this.canUseBackgroundLocation,
    required this.canUseGoogleCalendarSync,
    required this.requiresRegistrationForPurchase,
  });

  final bool canAddPlace;
  final bool canUseBackgroundLocation;
  final bool canUseGoogleCalendarSync;

  /// Until paid identity exists (PRD §3.4), purchase completion may be blocked.
  final bool requiresRegistrationForPurchase;
}
