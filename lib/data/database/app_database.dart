import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:sqlite3/sqlite3.dart';

part 'app_database.g.dart';

/// Place table (PRD R1–R4). Weekly presence is derived from Presence table.
class Places extends Table {
  TextColumn get placeId => text()();
  TextColumn get name => text()();
  TextColumn get address => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  IntColumn get syncStatusIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {placeId};
}

/// Presence: (placeId, date) -> present or not (PRD R6, R7).
class Presences extends Table {
  TextColumn get placeId => text()();
  DateTimeColumn get date => dateTime()();
  BoolColumn get isPresent => boolean()();
  IntColumn get source => integer()(); // 0 = auto, 1 = manual
  DateTimeColumn get firstDetectedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {placeId, date};
}

/// Sync record: (placeId, date) synced to Google Calendar (PRD R15 – no duplicate sync).
class SyncRecords extends Table {
  TextColumn get placeId => text()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get syncedAt => dateTime()();
  TextColumn get eventId => text()();

  @override
  Set<Column> get primaryKey => {placeId, date};
}

/// Key-value for app settings (e.g. calendar sync on/off).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Single-row subscription snapshot for entitlement resolution (IMPLEMENTATION_PLAN §5.1).
class SubscriptionSnapshots extends Table {
  /// Fixed id (e.g. `default`) — one logical row.
  TextColumn get rowId => text()();
  DateTimeColumn get activeUntil => dateTime().nullable()();
  TextColumn get productId => text().nullable()();
  TextColumn get provider => text().nullable()();
  DateTimeColumn get lastVerifiedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {rowId};
}

@DriftDatabase(
  tables: [Places, Presences, SyncRecords, Settings, SubscriptionSnapshots],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(subscriptionSnapshots);
      }
    },
  );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbDir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbDir.path, 'i_was_there.db'));

      if (Platform.isAndroid) {
        await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
      }
      // Use app temp dir; /tmp is not accessible on Android.
      final cachebase = (await getTemporaryDirectory()).path;
      sqlite3.tempDirectory = cachebase;

      return NativeDatabase.createInBackground(file);
    });
  }
}
