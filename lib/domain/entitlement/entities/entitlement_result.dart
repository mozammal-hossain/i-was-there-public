import 'entitlement_blocking_reason.dart';
import 'entitlement_capability.dart';
import 'subscription_status.dart';
import 'subscription_tier.dart';

/// Resolved entitlements for the current app state.
class EntitlementResult {
  const EntitlementResult({
    required this.tier,
    required this.subscriptionStatus,
    required this.capabilities,
    required this.blockingReasons,
  });

  final SubscriptionTier tier;
  final SubscriptionStatus subscriptionStatus;
  final EntitlementCapability capabilities;
  final List<EntitlementBlockingReason> blockingReasons;
}
