import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/account/data/local_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/home/data/local/local_jobs_repository.dart';
import 'package:nff_farmer_app/features/photos/data/local_photos_repository.dart';
import 'package:nff_farmer_app/features/photos/data/photo_files.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/records/data/local/local_records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/outbox_sync_service.dart';
import 'package:nff_farmer_app/features/sync/domain/network.dart';

import '../support/fake_server.dart';

const Account dara = Account(name: 'Dara', email: 'dara@example.com');
const Account bopha = Account(name: 'Bopha', email: 'bopha@example.com');

/// A phone with its own database, files and network.
class Phone {
  Phone(this.server, this.folder, {File? file})
    : db = AppDatabase(file == null ? NativeDatabase.memory() : NativeDatabase(file)) {
    sync = OutboxSyncService(
      db: db,
      server: server,
      network: network,
      photos: files,
      afterChange: const Duration(milliseconds: 5),
    );
  }

  final FakeServer server;
  final Directory folder;
  final AppDatabase db;
  final FakeNetwork network = FakeNetwork();
  late final PhotoFiles files = PhotoFiles(folder: () async => folder);
  late final OutboxSyncService sync;

  late final LocalAccountRepository accounts = LocalAccountRepository(db);
  late final LocalFarmsRepository farms = LocalFarmsRepository(db.farmsDao);
  late final LocalRecordsRepository records = LocalRecordsRepository(db.recordsDao);
  late final LocalJobsRepository jobs = LocalJobsRepository(db.jobsDao);

  /// Signs in here, and on the server as the user of the same name.
  Future<void> signIn(Account who) async {
    await accounts.save(who);
    server.users[await db.settingsDao.owner()] = 'user-${who.name}';
  }

  Future<String> addFarm(String name) async {
    final String id = newId();
    await farms.save(_farm(id, name));
    return id;
  }

  Future<void> addRecord(String farm, {int cost = 1000}) => records.add(
    WorkRecord(
      id: newId(),
      farmId: farm,
      kind: WorkKind.water,
      amount: 5,
      at: DateTime(2027, 1, 2, 8),
      cost: cost,
    ),
  );

  Future<void> addPhoto(String id, String farm, String record) async {
    await files.write(id, Uint8List.fromList(<int>[0xFF, 0xD8, 1]));
    await db.photosDao.add(
      PhotoRowsCompanion.insert(
        id: id,
        farmId: farm,
        recordId: record,
        takenAt: DateTime(2027, 1, 2),
      ),
    );
  }

  late final LocalPhotosRepository photos = LocalPhotosRepository(db.photosDao, files);

  /// The photo of the farmer, as the pages see it.
  Future<WorkPhoto?> get face async => (await photos.watchAll().first)
      .where((WorkPhoto p) => p.recordId == profilePhoto)
      .singleOrNull;

  Future<List<Farm>> get allFarms => farms.watchAll().first;
  Future<List<WorkRecord>> get allRecords => records.watchAll().first;
  Future<List<OutboxRow>> get outbox => db.select(db.outboxRows).get();

  /// Says that everything in the outbox was done [ago].
  Future<void> longAgo(Duration ago) => db
      .update(db.outboxRows)
      .write(OutboxRowsCompanion(createdAt: Value<DateTime>(DateTime.now().subtract(ago))));
}

Farm _farm(String id, String name) => Farm(
  id: id,
  name: name,
  crop: Crop.rice,
  land: LandKind.low,
  hectares: 1.5,
  plantedOn: DateTime(2026, 12),
  border: const <MapPoint>[MapPoint(13, 103), MapPoint(13, 103.1), MapPoint(13.1, 103.1)],
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeServer server;
  late Directory folder;
  final List<Phone> phones = <Phone>[];

  Phone phone({File? file}) {
    final Phone p = Phone(
      server,
      Directory('${folder.path}/${phones.length}')..createSync(),
      file: file,
    );
    phones.add(p);
    return p;
  }

  setUp(() {
    server = FakeServer();
    folder = Directory.systemTemp.createTempSync('nff_sync');
  });
  tearDown(() async {
    for (final Phone p in phones) {
      await p.sync.close();
      await p.db.close();
    }
    phones.clear();
    folder.deleteSync(recursive: true);
  });

  Map<String, JsonRow> onServer(String entity, [Account who = dara]) =>
      server.rows('user-${who.name}', entity);

  test('saved offline, closed and opened again: the data is still there', () async {
    server.online = false;
    final File file = File('${folder.path}/phone.sqlite');
    final Phone before = Phone(server, folder, file: file);
    await before.signIn(dara);
    final String farm = await before.addFarm('Canal');
    await before.addRecord(farm);
    await before.sync.sync();
    await before.sync.close();
    await before.db.close();

    final Phone after = phone(file: file);
    expect(await after.accounts.current(), dara);
    expect((await after.allFarms).single, _farm(farm, 'Canal'));
    expect(await after.allRecords, hasLength(1));
    expect(await after.outbox, hasLength(2));
  });

  test('a change and its outbox row are written together or not at all', () async {
    final Phone p = phone();
    final String farm = await p.addFarm('Canal');
    final int before = (await p.outbox).length;
    await expectLater(p.addRecord('no-such-farm'), throwsA(anything));
    expect(await p.outbox, hasLength(before));
    await p.db.customStatement('DROP TABLE outbox_rows');
    await expectLater(p.farms.save(_farm(farm, 'New name')), throwsA(anything));
    expect((await p.allFarms).single.name, 'Canal');
  });

  test('20 records offline, then internet: 20 on the server, no duplicates', () async {
    server.online = false;
    final Phone p = phone();
    await p.signIn(dara);
    final String farm = await p.addFarm('Canal');
    for (int i = 0; i < 20; i++) {
      await p.addRecord(farm);
    }
    await p.sync.sync();
    expect(p.sync.state.online, isFalse);
    expect(onServer('records'), isEmpty);

    server.online = true;
    await p.sync.sync(retryNow: true);
    expect(onServer('records'), hasLength(20));
    expect(await p.outbox, isEmpty);
    expect(await p.allRecords, hasLength(20));
    final List<RecordRow> rows = await p.db.select(p.db.recordRows).get();
    expect(rows.every((RecordRow r) => r.syncStatus == SyncStatus.synced), isTrue);

    await p.sync.sync();
    expect(onServer('records'), hasLength(20));
    expect(await p.allRecords, hasLength(20));
  });

  test('the internet stops in the middle: nothing is lost, nothing is double', () async {
    final Phone p = phone();
    await p.signIn(dara);
    final String farm = await p.addFarm('Canal');
    for (int i = 0; i < 30; i++) {
      await p.addRecord(farm);
    }
    // The server writes 27 changes. The phone hears only about the first 20.
    server.breakAfter = 27;
    await p.sync.sync();
    expect(onServer('records').length, 26);
    expect(await p.outbox, hasLength(11));
    expect((await p.outbox).every((OutboxRow r) => r.tries == 1 && r.nextTryAt != null), isTrue);
    expect(await p.allRecords, hasLength(30));

    server.online = true;
    await p.sync.sync(retryNow: true);
    expect(onServer('records'), hasLength(30));
    expect(await p.allRecords, hasLength(30));
    expect(await p.outbox, isEmpty);
  });

  test('the same farm edited on two phones: the newest change wins', () async {
    final Phone one = phone();
    final Phone two = phone();
    await one.signIn(dara);
    await two.signIn(dara);
    final String farm = await one.addFarm('Canal');
    await one.sync.sync();
    await two.sync.sync();
    expect((await two.allFarms).single, _farm(farm, 'Canal'));

    // Phone one is older but comes to the internet last.
    await one.farms.save(_farm(farm, 'Older'));
    await two.farms.save(_farm(farm, 'Newer'));
    for (final JsonRow r in onServer('farms').values) {
      r['changed_at'] = DateTime.now().subtract(const Duration(days: 3)).toUtc().toIso8601String();
    }
    await one.longAgo(const Duration(days: 2));
    await two.longAgo(const Duration(days: 1));
    await two.sync.sync();
    await one.sync.sync();
    await two.sync.sync();
    expect(onServer('farms')[farm]!['name'], 'Newer');
    expect((await one.allFarms).single.name, 'Newer');
    expect((await two.allFarms).single.name, 'Newer');
  });

  test('deleted on one phone, edited before that on the other: it stays deleted', () async {
    final Phone one = phone();
    final Phone two = phone();
    await one.signIn(dara);
    await two.signIn(dara);
    final String farm = await one.addFarm('Canal');
    await one.addRecord(farm);
    await one.longAgo(const Duration(days: 3));
    await one.sync.sync();
    await two.sync.sync();

    await two.farms.save(_farm(farm, 'Old edit'));
    await two.longAgo(const Duration(days: 2));
    await one.farms.remove(farm);
    expect(await one.allRecords, isEmpty);
    await one.longAgo(const Duration(days: 1));
    await one.sync.sync();
    await two.sync.sync();
    for (final Phone p in <Phone>[one, two]) {
      expect(await p.allFarms, isEmpty);
      expect(await p.allRecords, isEmpty);
      expect(await p.outbox, isEmpty);
    }
    // Marked, not really gone.
    expect(await two.db.select(two.db.farmRows).get(), hasLength(1));
  });

  test('deleted on one phone, edited later on the other: the farm and its diary stay', () async {
    final Phone one = phone();
    final Phone two = phone();
    await one.signIn(dara);
    await two.signIn(dara);
    final String farm = await one.addFarm('Canal');
    await one.addRecord(farm);
    await one.longAgo(const Duration(days: 3));
    await one.sync.sync();
    await two.sync.sync();

    await one.farms.remove(farm);
    await one.longAgo(const Duration(days: 2));
    await two.farms.save(_farm(farm, 'Newer edit'));
    await two.longAgo(const Duration(days: 1));
    await two.sync.sync();
    await one.sync.sync();
    await two.sync.sync();
    for (final Phone p in <Phone>[one, two]) {
      expect((await p.allFarms).single.name, 'Newer edit');
      expect(await p.allRecords, hasLength(1));
    }
  });

  test('guest data stays after sign in and goes to the account', () async {
    final Phone p = phone();
    final String farm = await p.addFarm('Made as a guest');
    await p.addRecord(farm);
    await p.jobs.set(
      JobTick(farmId: farm, need: FarmNeed.water, day: DateTime(2027, 1, 2)),
      done: true,
    );
    await p.sync.sync();
    expect(server.data, isEmpty);

    await p.signIn(dara);
    expect((await p.allFarms).single.name, 'Made as a guest');
    expect(await p.allRecords, hasLength(1));
    await p.sync.sync();
    expect(onServer('farms'), hasLength(1));
    expect(onServer('records'), hasLength(1));
    expect(onServer('jobs'), hasLength(1));
  });

  test('a wrong message of the phone about the network does not last', () async {
    final Phone p = phone();
    await p.sync.start();
    await p.sync.sync();
    expect(p.sync.state.online, isTrue);
    // The phone says "none", but it is connected.
    p.network
      ..become(NetworkKind.none)
      ..kind = NetworkKind.wifi;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(p.sync.state.online, isTrue);
  });

  test('a phone that is really offline stays offline', () async {
    final Phone p = phone();
    await p.sync.start();
    await p.sync.sync();
    p.network.become(NetworkKind.none);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(p.sync.state.online, isFalse);
    p.network.become(NetworkKind.mobile);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(p.sync.state.online, isTrue);
  });

  group('the place of a farm', () {
    const MapPoint here = MapPoint(11.55, 104.92);

    test('comes to the other phone', () async {
      final Phone one = phone();
      final Phone two = phone();
      await one.signIn(dara);
      await two.signIn(dara);
      final String farm = await one.addFarm('Canal');
      await one.farms.save((await one.allFarms).single.withPosition(here));
      await one.sync.sync();
      await two.sync.sync();
      expect(onServer('farms')[farm]!['latitude'], here.latitude);
      expect((await two.allFarms).single.position, here);
    });

    test('stays on the phone when the server does not know places yet', () async {
      final Phone p = phone();
      await p.signIn(dara);
      final String farm = await p.addFarm('Canal');
      await p.farms.save((await p.allFarms).single.withPosition(here));
      await p.sync.sync();
      onServer('farms')[farm]!
        ..remove('latitude')
        ..remove('longitude')
        ..['name'] = 'Changed elsewhere'
        ..['updated_at'] = DateTime.now().add(const Duration(seconds: 5)).toUtc().toIso8601String();
      await p.sync.sync();
      final Farm after = (await p.allFarms).single;
      expect((after.name, after.position), ('Changed elsewhere', here));
    });
  });

  test('two accounts on one phone never see or send the farms of the other', () async {
    final Phone p = phone();
    await p.signIn(dara);
    await p.addFarm('Of Dara');
    await p.accounts.signOut();
    expect(await p.allFarms, isEmpty);

    await p.signIn(bopha);
    expect(await p.allFarms, isEmpty);
    await p.addFarm('Of Bopha');
    await p.sync.sync();
    expect(onServer('farms'), isEmpty);
    expect(onServer('farms', bopha).values.single['name'], 'Of Bopha');

    // What Dara could not send before signing out is sent after coming back.
    await p.accounts.signOut();
    await p.signIn(dara);
    expect((await p.allFarms).single.name, 'Of Dara');
    await p.sync.sync();
    expect(onServer('farms').values.single['name'], 'Of Dara');
  });

  test('an open page changes by itself when another person signs in', () async {
    final Phone p = phone();
    await p.signIn(dara);
    await p.addFarm('Of Dara');
    final Future<void> seen = expectLater(
      p.farms.watchAll().map((List<Farm> f) => f.length).distinct(),
      emitsInOrder(<int>[1, 0]),
    );
    await p.allFarms;
    await p.accounts.signOut();
    await seen;
  });

  test('the server speaks with another user: nothing is sent', () async {
    final Phone p = phone();
    await p.signIn(dara);
    await p.sync.sync();
    await p.addFarm('Of Dara');
    server.users[await p.db.settingsDao.owner()] = 'user-Bopha';
    await p.sync.sync();
    expect(p.sync.state.connected, isFalse);
    expect(onServer('farms', bopha), isEmpty);
    expect(await p.outbox, hasLength(1));
  });

  test('an empty answer or an error of the server removes nothing', () async {
    final Phone p = phone();
    await p.signIn(dara);
    final String farm = await p.addFarm('Canal');
    await p.addRecord(farm);
    await p.sync.sync();
    server.data.clear();
    await p.sync.sync();
    expect(await p.allFarms, hasLength(1));
    server.users.clear();
    await p.sync.sync();
    expect(await p.allRecords, hasLength(1));
    expect(await p.accounts.current(), dara, reason: 'still signed in on the phone');
  });

  test('a refused change waits, the others go on', () async {
    final Phone p = phone();
    await p.signIn(dara);
    final String bad = await p.addFarm('Bad');
    await p.addRecord(bad);
    final String good = await p.addFarm('Good');
    await p.addRecord(good);
    server.refused.add(bad);
    await p.sync.sync();
    expect(onServer('farms').keys, <String>[good]);
    expect(onServer('records'), hasLength(1));
    final List<OutboxRow> left = await p.outbox;
    expect(left.map((OutboxRow r) => r.entity), <SyncEntity>[SyncEntity.farms, SyncEntity.records]);
    expect(left.first.lastError, '23514');

    server.refused.clear();
    await p.sync.sync(retryNow: true);
    expect(onServer('records'), hasLength(2));
    expect(await p.outbox, isEmpty);
  });

  test('only one sync at a time, also with the background work', () async {
    final Phone p = phone();
    await p.signIn(dara);
    await p.addRecord(await p.addFarm('Canal'));
    final OutboxSyncService background = OutboxSyncService(
      db: p.db,
      server: server,
      network: p.network,
      photos: p.files,
    );
    await Future.wait(<Future<void>>[p.sync.sync(), p.sync.sync(), background.sync()]);
    await background.close();
    expect(server.mostRunning, 1);
    expect(onServer('records'), hasLength(1));
    // A lock that a crash left behind ends by itself.
    expect(
      await p.db.syncDao.lock('crashed', DateTime.now().subtract(const Duration(seconds: 1))),
      isTrue,
    );
    expect(await p.db.syncDao.lock('next', DateTime.now().add(const Duration(seconds: 1))), isTrue);
    expect(
      await p.db.syncDao.lock('other', DateTime.now().add(const Duration(seconds: 1))),
      isFalse,
    );
    await p.db.syncDao.unlock('next');
  });

  test('many rows come in pages, and later only what is new', () async {
    final Phone one = phone();
    await one.signIn(dara);
    final String farm = await one.addFarm('Canal');
    for (int i = 0; i < 450; i++) {
      await one.addRecord(farm);
    }
    await one.sync.sync();
    final Phone two = phone();
    await two.signIn(dara);
    await two.sync.sync();
    expect(await two.allRecords, hasLength(450));
    expect(server.log.where((String l) => l == 'push 20').length, greaterThan(20));

    for (final JsonRow r in onServer('records').values) {
      r['updated_at'] = DateTime.utc(2026).toIso8601String();
    }
    await one.addRecord(farm);
    await one.sync.sync();
    server.log.clear();
    await two.sync.sync();
    expect(await two.allRecords, hasLength(451));
    expect(server.log.where((String l) => l == 'pull records'), hasLength(1));
  });

  test('photos go last, one at a time, and only on Wi-Fi when that is chosen', () async {
    final Phone one = phone();
    await one.signIn(dara);
    final String farm = await one.addFarm('Canal');
    await one.addRecord(farm);
    final String record = (await one.allRecords).single.id;
    await one.addPhoto('p1', farm, record);
    await one.addPhoto('p2', farm, record);

    one.network.kind = NetworkKind.mobile;
    await one.sync.sync();
    expect(onServer('photos'), hasLength(2));
    expect(server.photos, isEmpty);
    expect(one.sync.state.photosWaitForWifi, isTrue);

    one.network.kind = NetworkKind.wifi;
    server.log.clear();
    await one.sync.sync();
    expect(server.photos, hasLength(2));
    final int first = server.log.indexOf('upload');
    expect(server.log.skip(first), everyElement('upload'));

    final Phone two = phone();
    await two.signIn(dara);
    await two.sync.sync();
    expect(await two.files.read('p1'), isNotNull);
    expect(await two.files.read('p2'), isNotNull);

    await one.addPhoto('p3', farm, record);
    one.network.kind = NetworkKind.mobile;
    await one.db.settingsDao.writeAll(const <String, String>{'photosOnWifiOnly': 'false'});
    await one.sync.sync();
    expect(server.photos, hasLength(3));
  });

  test('settings and profile follow to a new phone, which does not overwrite them', () async {
    final Phone one = phone();
    await one.signIn(dara);
    await one.db.settingsDao.writeAll(const <String, String>{'look': 'dark'});
    await one.sync.sync();
    await one.accounts.save(dara.copyWith(name: 'Dara', placeCode: '21010101'));
    await one.sync.sync();

    final Phone two = phone();
    await two.db.settingsDao.writeAll(const <String, String>{'look': 'light'});
    await two.db.syncDao.enqueue(SyncEntity.settings, 'app');
    await two.signIn(dara);
    await two.sync.sync();
    expect((await two.accounts.current())?.placeCode, '21010101');
    expect(await two.db.settingsDao.read('look'), 'dark');
    await one.sync.sync();
    expect(await one.db.settingsDao.read('look'), 'dark');
  });

  group('the photo of the farmer', () {
    final Uint8List picture = img.encodeJpg(img.Image(width: 40, height: 30));
    final Uint8List other = img.encodeJpg(img.Image(width: 50, height: 60));

    test('is kept without internet, then goes up and to the other phone', () async {
      final Phone one = phone();
      await one.signIn(dara);
      server.online = false;
      await one.photos.setProfile(picture);
      await one.longAgo(const Duration(minutes: 60));
      await expectLater(one.sync.sync(), completes);
      final WorkPhoto first = (await one.face)!;
      expect(File(first.path!).existsSync(), isTrue);
      expect(server.photos, isEmpty);

      server.online = true;
      await one.db.syncDao.retryNow(await one.db.settingsDao.owner());
      await one.sync.sync();
      expect((onServer('settings')['profile']!['data']! as JsonRow)['photo'], first.id);
      expect(server.photos.keys, <String>['user-Dara/${first.id}']);
      // It is no photo of work.
      expect(onServer('photos'), isEmpty);
      expect(await one.db.photosDao.watchNotUploaded().first, 0);

      final Phone two = phone();
      await two.signIn(dara);
      await two.sync.sync();
      expect((await two.face)!.id, first.id);
      expect(await two.files.read(first.id), await one.files.read(first.id));

      // Another name does not lose the photo.
      await two.accounts.save(dara.copyWith(name: 'Dara C'));
      await two.longAgo(const Duration(minutes: 40));
      await two.sync.sync();
      await one.sync.sync();
      expect((await one.face)!.id, first.id);
      expect((await one.accounts.current())!.name, 'Dara C');

      // A new one replaces it on both, and the old file is gone.
      await two.photos.setProfile(other);
      await two.longAgo(const Duration(minutes: 20));
      await two.sync.sync();
      await one.sync.sync();
      final WorkPhoto second = (await one.face)!;
      expect(second.id, isNot(first.id));
      expect(File(second.path!).existsSync(), isTrue);
      expect(await two.files.read(first.id), isNull);

      await one.photos.setProfile(null);
      await one.sync.sync();
      await two.sync.sync();
      expect(await one.face, isNull);
      expect(await two.face, isNull);
    });

    test('an older profile without a photo takes nothing away', () async {
      final Phone p = phone();
      await p.signIn(dara);
      await p.photos.setProfile(picture);
      await p.sync.sync();
      final String id = (await p.face)!.id;
      (onServer('settings')['profile']!)
        ..['data'] = <String, Object?>{'name': 'Dara', 'placeCode': '21'}
        ..['updated_at'] = DateTime.now().add(const Duration(seconds: 1)).toUtc().toIso8601String();
      await p.sync.sync();
      expect((await p.accounts.current())!.placeCode, '21');
      expect((await p.face)!.id, id);
    });

    test('belongs to one person, and a file that is no picture changes nothing', () async {
      final Phone p = phone();
      await p.signIn(dara);
      await p.photos.setProfile(picture);
      final String id = (await p.face)!.id;
      await expectLater(p.photos.setProfile(Uint8List.fromList(<int>[1, 2, 3])), throwsA(anything));
      expect((await p.face)!.id, id);
      await p.accounts.signOut();
      expect(await p.face, isNull);
      await p.signIn(bopha);
      expect(await p.face, isNull);
      await p.accounts.signOut();
      await p.signIn(dara);
      expect((await p.face)!.id, id);
    });
  });

  test('it syncs by itself after a change, and when the internet returns', () async {
    final Phone p = phone();
    await p.signIn(dara);
    await p.sync.start();
    final String farm = await p.addFarm('Canal');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(onServer('farms'), hasLength(1));

    server.online = false;
    p.network.become(NetworkKind.none);
    await p.addRecord(farm);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect((p.sync.state.online, p.sync.state.waiting), (false, 1));

    server.online = true;
    p.network.become(NetworkKind.mobile);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(onServer('records'), hasLength(1));
    expect((p.sync.state.online, p.sync.state.waiting, p.sync.state.failed), (true, 0, false));
    expect(p.sync.state.lastSync, isNotNull);
  });

  test('a network without internet does not count as online', () async {
    final Phone p = phone();
    server.online = false;
    expect(await p.sync.checkOnline(), isFalse);
  });
}
