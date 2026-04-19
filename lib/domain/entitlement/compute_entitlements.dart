import 'entities/entitlement_blocking_reason.dart';
import 'entities/entitlement_capability.dart';
import 'entities/entitlement_result.dart';
import 'entities/entitlement_snapshot.dart';
import 'entities/subscription_status.dart';
import 'entities/subscription_tier.dart';

/// All synchronous inputs for [computeEntitlements] (avoids >3-parameter methods).
class EntitlementInputs {
  const EntitlementInputs({
    required this.snapshot,
    required this.placeCount,
    required this.backgroundPermissionGranted,
    required this.calendarSyncEnabled,
    required this.googleAccountConnected,
    required this.isRegisteredForPaid,
    required this.now,
  });

  final EntitlementSnapshot snapshot;
  final int placeCount;
  final bool backgroundPermissionGranted;
  final bool calendarSyncEnabled;
  final bool googleAccountConnected;
  final bool isRegisteredForPaid;
  final DateTime now;
}

/// Pure resolver: subscription snapshot + counts + ports → [EntitlementResult].
EntitlementResult computeEntitlements(EntitlementInputs input) {
  final status = _resolveSubscriptionStatus(input.snapshot, input.now);
  final tier = _resolveTier(status, input.snapshot, input.now);

  final canAddPlace = !(tier == SubscriptionTier.free && input.placeCount >= 2);

  final paidAndActive =
      tier == SubscriptionTier.paid && status == SubscriptionStatus.active;

  final canUseBackgroundLocation =
      paidAndActive && input.backgroundPermissionGranted;

  final canUseGoogleCalendarSync =
      paidAndActive &&
      input.calendarSyncEnabled &&
      input.googleAccountConnected;

  final capabilities = EntitlementCapability(
    canAddPlace: canAddPlace,
    canUseBackgroundLocation: canUseBackgroundLocation,
    canUseGoogleCalendarSync: canUseGoogleCalendarSync,
    requiresRegistrationForPurchase: !input.isRegisteredForPaid,
  );

  final blockingReasons = _blockingReasons(
    tier: tier,
    status: status,
    placeCount: input.placeCount,
    backgroundPermissionGranted: input.backgroundPermissionGranted,
    calendarSyncEnabled: input.calendarSyncEnabled,
    googleAccountConnected: input.googleAccountConnected,
  );

  return EntitlementResult(
    tier: tier,
    subscriptionStatus: status,
    capabilities: capabilities,
    blockingReasons: blockingReasons,
  );
}

SubscriptionStatus _resolveSubscriptionStatus(
  EntitlementSnapshot s,
  DateTime now,
) {
  final activeUntil = s.activeUntil;
  if (activeUntil != null && now.isBefore(activeUntil)) {
    return SubscriptionStatus.active;
  }
  if (activeUntil != null && !now.isBefore(activeUntil)) {
    return SubscriptionStatus.lapsed;
  }
  if (s.productId != null && activeUntil == null) {
    return SubscriptionStatus.pending;
  }
  return SubscriptionStatus.unknown;
}

SubscriptionTier _resolveTier(
  SubscriptionStatus status,
  EntitlementSnapshot s,
  DateTime now,
) {
  if (status == SubscriptionStatus.active &&
      s.activeUntil != null &&
      now.isBefore(s.activeUntil!)) {
    return SubscriptionTier.paid;
  }
  return SubscriptionTier.free;
}

List<EntitlementBlockingReason> _blockingReasons({
  required SubscriptionTier tier,
  required SubscriptionStatus status,
  required int placeCount,
  required bool backgroundPermissionGranted,
  required bool calendarSyncEnabled,
  required bool googleAccountConnected,
}) {
  final reasons = <EntitlementBlockingReason>[];
  if (tier == SubscriptionTier.free && placeCount >= 2) {
    reasons.add(EntitlementBlockingReason.placeLimitReached);
  }
  if (status == SubscriptionStatus.lapsed) {
    reasons.add(EntitlementBlockingReason.subscriptionExpired);
  }
  final paidAndActive =
      tier == SubscriptionTier.paid && status == SubscriptionStatus.active;
  if (paidAndActive && !backgroundPermissionGranted) {
    reasons.add(EntitlementBlockingReason.backgroundPermissionMissing);
  }
  if (paidAndActive && calendarSyncEnabled && !googleAccountConnected) {
    reasons.add(EntitlementBlockingReason.googleAccountMissing);
  }
  return reasons;
}
