import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/data/local_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/saved_sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/home/data/local/local_jobs_repository.dart';
import 'package:nff_farmer_app/features/home/domain/farm_job.dart';
import 'package:nff_farmer_app/features/records/data/local/local_records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

/// Runs on a real SQLite database in memory.
import '../support/ground.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    AppClock.stopAt(AppClock.sampleNow);
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    AppClock.stopAt(null);
    await db.close();
  });

  final List<MapPoint> corners = <MapPoint>[at(0, 0), at(100, 0), at(100, 80), at(0, 80)];
  final Farm farm = Farm(
    id: 'canal',
    name: 'ស្រែមាត់ព្រែក',
    crop: Crop.rice,
    land: LandKind.low,
    hectares: .8,
    plantedOn: DateTime(2026, 12, 1),
    border: corners,
  );

  test('a farm comes back with its border in the right order', () async {
    final LocalFarmsRepository farms = LocalFarmsRepository(db.farmsDao);
    await farms.save(farm);
    expect(await farms.watchAll().first, <Farm>[farm]);
  });

  test('saving again replaces the farm and its border', () async {
    final LocalFarmsRepository farms = LocalFarmsRepository(db.farmsDao);
    await farms.save(farm);
    final Farm smaller = farm.withBorder(corners.sublist(0, 3));
    await farms.save(smaller);
    expect(await farms.watchAll().first, <Farm>[smaller]);
  });

  test('sample farms are added once, and a drawn field stays', () async {
    SavedSampleFarms open() => SavedSampleFarms(LocalFarmsRepository(db.farmsDao), db.settingsDao);
    final List<Farm> first = await open().watchAll().first;
    expect(first.map((Farm f) => f.id), <String>['canal', 'road', 'banana']);

    final Farm drawn = first.first.withBorder(corners);
    await open().save(drawn);
    final List<Farm> again = await open().watchAll().first;
    expect(again, hasLength(3));
    expect(again.first.border, corners);
  });

  test('records come newest first', () async {
    await LocalFarmsRepository(db.farmsDao).save(farm);
    final LocalRecordsRepository records = LocalRecordsRepository(db.recordsDao);
    WorkRecord water(String id, int day) => WorkRecord(
      id: id,
      farmId: 'canal',
      kind: WorkKind.water,
      amount: 5,
      at: DateTime(2027, 1, day),
      cost: 1000,
    );
    await records.add(water('old', 2));
    await records.add(water('new', 5));
    expect(await records.watchAll().first, <WorkRecord>[water('new', 5), water('old', 2)]);
  });

  test('a job for today can be ticked', () async {
    await db
        .into(db.jobRows)
        .insert(
          JobRowsCompanion.insert(
            id: 'water',
            title: 'Let water in',
            farmName: 'Canal field',
            due: 'by 9:00',
            day: AppClock.now().dayOnly,
          ),
        );
    final LocalJobsRepository jobs = LocalJobsRepository(db.jobsDao);
    await jobs.setDone('water', done: true);
    final List<FarmJob> today = await jobs.watchToday().first;
    expect(today.single.done, isTrue);
  });

  test('a Google account comes back by its address', () async {
    final LocalAccountRepository accounts = LocalAccountRepository(db.settingsDao);
    const Account dara = Account(name: 'Dara', email: 'dara@example.com');
    await accounts.save(dara);
    expect(await accounts.current(), dara);
    expect(await accounts.findByEmail('dara@example.com'), dara);
    expect(await accounts.findByEmail('other@example.com'), isNull);
  });

  test('signing out keeps the details on the phone', () async {
    final LocalAccountRepository accounts = LocalAccountRepository(db.settingsDao);
    const Account dara = Account(name: 'Dara', phone: '98 765 432', placeCode: '21010101');
    await accounts.save(dara);
    expect(await accounts.current(), dara);
    await accounts.signOut();
    expect(await accounts.current(), isNull);
    expect(await accounts.find('98765432'), dara);
  });
}
