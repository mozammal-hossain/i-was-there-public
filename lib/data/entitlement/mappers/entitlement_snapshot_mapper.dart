import 'package:drift/drift.dart';

import '../../../domain/entitlement/entities/entitlement_snapshot.dart';
import '../../database/app_database.dart';

/// Maps Drift subscription row ↔ domain [EntitlementSnapshot].
class EntitlementSnapshotMapper {
  EntitlementSnapshotMapper._();

  static const singletonRowId = 'default';

  static EntitlementSnapshot fromDrift(SubscriptionSnapshot row) {
    return EntitlementSnapshot(
      activeUntil: row.activeUntil,
      productId: row.productId,
      provider: row.provider,
      lastVerifiedAt: row.lastVerifiedAt,
    );
  }

  static SubscriptionSnapshotsCompanion toCompanion(
    EntitlementSnapshot snapshot,
  ) {
    return SubscriptionSnapshotsCompanion.insert(
      rowId: singletonRowId,
      activeUntil: Value(snapshot.activeUntil),
      productId: Value(snapshot.productId),
      provider: Value(snapshot.provider),
      lastVerifiedAt: Value(snapshot.lastVerifiedAt),
    );
  }
}
