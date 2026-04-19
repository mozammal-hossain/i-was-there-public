import '../entities/entitlement_snapshot.dart';

/// Local subscription snapshot read/write (remote refresh TBD).
abstract class SubscriptionRepository {
  Future<EntitlementSnapshot> getSnapshot();
  Future<void> saveSnapshot(EntitlementSnapshot snapshot);
}
