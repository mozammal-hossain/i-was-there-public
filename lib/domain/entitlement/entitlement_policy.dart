import 'entities/entitlement_result.dart';

/// Shared check for background workers (see IMPLEMENTATION_PLAN §5.3).
bool computeCanUseBackgroundLocation(EntitlementResult result) =>
    result.capabilities.canUseBackgroundLocation;
