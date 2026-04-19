import 'package:injectable/injectable.dart';

import '../../../domain/entitlement/entities/entitlement_snapshot.dart';
import '../../../domain/entitlement/repositories/subscription_repository.dart';
import '../../database/app_database.dart';
import '../mappers/entitlement_snapshot_mapper.dart';

@LazySingleton(as: SubscriptionRepository)
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<EntitlementSnapshot> getSnapshot() async {
    final row =
        await (_db.select(_db.subscriptionSnapshots)..where(
              (t) => t.rowId.equals(EntitlementSnapshotMapper.singletonRowId),
            ))
            .getSingleOrNull();
    if (row == null) return EntitlementSnapshot.empty;
    return EntitlementSnapshotMapper.fromDrift(row);
  }

  @override
  Future<void> saveSnapshot(EntitlementSnapshot snapshot) async {
    await _db
        .into(_db.subscriptionSnapshots)
        .insertOnConflictUpdate(
          EntitlementSnapshotMapper.toCompanion(snapshot),
        );
  }
}
