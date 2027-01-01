import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/account/data/local/accounts_table.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_dao.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_tables.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_dao.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_table.dart';
import 'package:nff_farmer_app/features/photos/data/local/photos_dao.dart';
import 'package:nff_farmer_app/features/photos/data/local/photos_table.dart';
import 'package:nff_farmer_app/features/records/data/local/records_dao.dart';
import 'package:nff_farmer_app/features/records/data/local/records_table.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_dao.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_notes_table.dart';
import 'package:nff_farmer_app/features/weather/data/local/weather_dao.dart';
import 'package:nff_farmer_app/features/weather/data/local/weather_table.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

part 'app_database.g.dart';

/// The one database of the app, and the only source of the pages.
///
/// Tables and DAOs live in their feature. This class only lists them.
///
/// After a change to any table: raise [schemaVersion], add a step to
/// [migration], run `dart run build_runner build`, then save the new schema
/// for the migration test: `docs/OFFLINE_SYNC.md` has the commands.
@DriftDatabase(
  tables: <Type>[
    SettingsRows,
    AccountRows,
    FarmRows,
    BorderPointRows,
    RecordRows,
    JobRows,
    PhotoRows,
    WeatherRows,
    OutboxRows,
    SyncNotes,
  ],
  daos: <Type>[SettingsDao, FarmsDao, RecordsDao, JobsDao, PhotosDao, WeatherDao, SyncDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(
    name: AppConstants.databaseName,
    native: DriftNativeOptions(
      // The background work opens the same file. Each waits for the other.
      setup: (CommonDatabase db) => db
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA busy_timeout = 5000'),
    ),
  );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await transaction(() => _toVersion2(m));
      } else if (from < 3) {
        await transaction(() => _toVersion3(m));
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Version 2 works with a server: each row has an owner, and every change
  /// goes through the outbox.
  Future<void> _toVersion2(Migrator m) async {
    await m.createTable(accountRows);
    await m.createTable(photoRows);
    await m.createTable(weatherRows);
    await m.createTable(outboxRows);
    await m.createTable(syncNotes);
    for (final TableInfo<Table, Object?> table in <TableInfo<Table, Object?>>[farmRows, jobRows]) {
      for (final GeneratedColumn<Object> column in table.$columns) {
        // The farms get their place here too, because the steps below read them.
        if (_since2.contains(column.$name) ||
            (table == farmRows && _farmsSince3.contains(column.$name)) ||
            (table == jobRows && _jobsSince2.contains(column.$name))) {
          await m.addColumn(table, column);
        }
      }
    }
    // Also drops `sent`, which nothing ever used.
    await m.alterTable(
      TableMigration(
        recordRows,
        newColumns: <GeneratedColumn<Object>>[
          for (final GeneratedColumn<Object> c in recordRows.$columns)
            if (_since2.contains(c.$name)) c,
        ],
      ),
    );
    for (final Index index in <Index>[
      farmsByOwner,
      recordsByOwner,
      jobsByOwner,
      photosByRecord,
      outboxByEntity,
    ]) {
      await m.createIndex(index);
    }

    // The account was a few settings. Its farms stay with it, also when it is
    // signed out just now.
    final Map<String, String> v = await settingsDao.readAll();
    final String phone = v['account.phone'] ?? '';
    final String email = v['account.email'] ?? '';
    String owner = guestOwner;
    if (phone.isNotEmpty || email.isNotEmpty) {
      owner = newId();
      await into(accountRows).insert(
        AccountRowsCompanion.insert(
          id: owner,
          name: v['account.name'] ?? '',
          phone: Value<String>(phone),
          email: Value<String>(email),
          placeCode: Value<String>(v['account.placeCode'] ?? ''),
          sharedWith: Value<String>(v['account.sharedWith'] ?? ''),
        ),
      );
      if (v['account.signedIn'] == 'true') {
        await settingsDao.setOwner(owner);
      }
    }
    await settingsDao.forget(v.keys.where((String k) => k.startsWith('account.')));
    for (final String table in <String>['farm_rows', 'record_rows', 'job_rows']) {
      await customStatement('UPDATE $table SET owner_id = ?', <Object>[owner]);
    }
    await customStatement('UPDATE farm_rows SET updated_at = added_at');
    await customStatement('UPDATE record_rows SET updated_at = "at"');

    // Nothing of version 1 was ever sent.
    for (final FarmRow f in await select(farmRows).get()) {
      await syncDao.enqueue(SyncEntity.farms, f.id, owner: owner);
    }
    for (final RecordRow r in await select(recordRows).get()) {
      await syncDao.enqueue(SyncEntity.records, r.id, owner: owner);
    }
  }

  /// Version 3: a farm has a place for the weather, and the weather comes from
  /// another service. The step to version 2 makes these columns already.
  Future<void> _toVersion3(Migrator m) async {
    await m.addColumn(farmRows, farmRows.latitude);
    await m.addColumn(farmRows, farmRows.longitude);
    await m.addColumn(weatherRows, weatherRows.outlook);
    await m.addColumn(weatherRows, weatherRows.outlookAt);
    // Nobody can read the answers of the old service any more.
    await delete(weatherRows).go();
  }

  static const Set<String> _since2 = <String>{
    'owner_id',
    'updated_at',
    'deleted_at',
    'sync_status',
  };
  static const Set<String> _jobsSince2 = <String>{'farm_id', 'need'};
  static const Set<String> _farmsSince3 = <String>{'latitude', 'longitude'};
}
