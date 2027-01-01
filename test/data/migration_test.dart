import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/data/local_account_repository.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/records/data/local/local_records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:sqlite3/common.dart';

import '../generated/schema.dart';

/// Fills a database of version 1 the way that version wrote it.
void _fill(CommonDatabase db, {required bool account, bool signedIn = true}) {
  const int added = 1798000000;
  for (int i = 0; i < 3; i++) {
    db
      ..execute(
        'INSERT INTO farm_rows (id, name, crop, land, hectares, planted_on, status, added_at) '
        "VALUES ('farm-$i-17', 'ស្រែ $i', 'rice', 'low', 1.5, ${added - 1000}, 'justAdded', ${added + i})",
      )
      ..execute("INSERT INTO border_point_rows VALUES ('farm-$i-17', 0, 103.1, 13.1)")
      ..execute("INSERT INTO border_point_rows VALUES ('farm-$i-17', 1, 103.2, 13.1)")
      ..execute("INSERT INTO border_point_rows VALUES ('farm-$i-17', 2, 103.2, 13.2)");
    for (int r = 0; r < 4; r++) {
      db.execute(
        'INSERT INTO record_rows (id, farm_id, kind, amount, "at", cost, income, title) '
        "VALUES ('record-$i-$r', 'farm-$i-17', 'water', $r, ${added + r}, 1000, 0, NULL)",
      );
    }
  }
  db
    ..execute("INSERT INTO job_rows VALUES ('job-1', 'Water', 'Field', 'Today', $added, 1)")
    ..execute("INSERT INTO settings_rows VALUES ('language', 'khmer')");
  if (account) {
    for (final (String k, String v) in <(String, String)>[
      ('account.signedIn', '$signedIn'),
      ('account.name', 'Dara'),
      ('account.phone', '98 765 432'),
      ('account.email', ''),
      ('account.placeCode', '21'),
      ('account.sharedWith', 'family'),
    ]) {
      db.execute('INSERT INTO settings_rows VALUES (?, ?)', <Object>[k, v]);
    }
  }
}

void main() {
  late SchemaVerifier verifier;
  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  for (final int old in <int>[1, 2]) {
    test('the tables of version 3 are right when the phone had version $old', () async {
      final AppDatabase db = AppDatabase(await verifier.startAt(old));
      await verifier.migrateAndValidate(db, 3);
      await db.close();
    });
  }

  test('version 2 keeps its farms, and forgets the old weather', () async {
    final InitializedSchema v1 = await verifier.schemaAt(2);
    v1.rawDatabase
      ..execute(
        'INSERT INTO farm_rows (id, name, crop, land, hectares, status, added_at) '
        "VALUES ('a', 'Canal', 'rice', 'low', 1.5, 'justAdded', 1798000000)",
      )
      ..execute("INSERT INTO weather_rows VALUES ('11.55,104.92', '{}', 1798000000)");
    final AppDatabase db = AppDatabase(NativeDatabase.opened(v1.rawDatabase));
    final LocalFarmsRepository farms = LocalFarmsRepository(db.farmsDao);
    final Farm farm = (await farms.watchAll().first).single;
    expect((farm.name, farm.place), ('Canal', null));
    expect(await db.select(db.weatherRows).get(), isEmpty);
    await farms.save(farm.withPosition(const MapPoint(13.1, 103.2)));
    expect((await farms.watchAll().first).single.place, const MapPoint(13.1, 103.2));
    await db.close();
  });

  for (final (String name, bool account, bool signedIn) in <(String, bool, bool)>[
    ('of a guest', false, false),
    ('of a signed in farmer', true, true),
    ('of a farmer who signed out', true, false),
  ]) {
    test('version 1 $name keeps all data', () async {
      final InitializedSchema v1 = await verifier.schemaAt(1);
      _fill(v1.rawDatabase, account: account, signedIn: signedIn);
      final AppDatabase db = AppDatabase(NativeDatabase.opened(v1.rawDatabase));
      final LocalAccountRepository accounts = LocalAccountRepository(db);
      if (account && !signedIn) {
        expect(await accounts.current(), isNull);
        expect(await LocalFarmsRepository(db.farmsDao).watchAll().first, isEmpty);
        await accounts.save((await accounts.find('98765432'))!);
      }
      if (account) {
        expect((await accounts.current())?.placeCode, '21');
      }
      final List<Farm> farms = await LocalFarmsRepository(db.farmsDao).watchAll().first;
      final List<WorkRecord> records = await LocalRecordsRepository(db.recordsDao).watchAll().first;
      expect(farms.map((Farm f) => f.name), <String>['ស្រែ 0', 'ស្រែ 1', 'ស្រែ 2']);
      expect(farms.every((Farm f) => f.border.length == 3 && f.hectares == 1.5), isTrue);
      expect(records, hasLength(12));
      expect(await db.select(db.jobRows).get(), hasLength(1));
      expect((await db.settingsDao.readAll())['language'], 'khmer');
      // Everything will be sent, each farm before its records.
      final List<OutboxRow> outbox = await db.select(db.outboxRows).get();
      expect(outbox, hasLength(15));
      expect(outbox.take(3).every((OutboxRow r) => r.entityId.startsWith('farm-')), isTrue);
      await db.close();
    });
  }
}
