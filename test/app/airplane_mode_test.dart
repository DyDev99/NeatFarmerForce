import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/localization/strings_km.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/data/local_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/important_farm.dart';
import 'package:nff_farmer_app/features/photos/data/photo_files.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/sync/data/mock_sync_service.dart';
import 'package:nff_farmer_app/features/sync/data/outbox_sync_service.dart';
import 'package:nff_farmer_app/features/sync/domain/network.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/presentation/sync_words.dart';

import '../support/fake_server.dart';
import '../support/ground.dart';
import '../support/test_app.dart';
import '../support/weather.dart';

const Account _dara = Account(name: 'Dara', email: 'dara@example.com', placeCode: '21');

Farm _farm(String id, String name) => Farm(
  id: id,
  name: name,
  crop: Crop.rice,
  land: LandKind.low,
  hectares: .8,
  plantedOn: DateTime.now().subtract(const Duration(days: 40)),
  border: <MapPoint>[at(0, 0), at(100, 0), at(100, 80)],
);

/// The real app on SQLite, in airplane mode, with two farms.
Future<AppDatabase> _open(
  WidgetTester tester, {
  required AppRoute at,
  Object? arguments,
  AppLanguage language = AppLanguage.english,
  bool signedIn = true,
}) async {
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  if (signedIn) {
    await LocalAccountRepository(db).save(_dara);
  }
  final LocalFarmsRepository farms = LocalFarmsRepository(db.farmsDao);
  await farms.save(_farm('one', 'Canal'));
  await farms.save(_farm('two', 'Road'));
  await startApp(
    tester,
    at: at,
    arguments: arguments,
    signedIn: signedIn,
    account: _dara,
    settings: AppSettings(language: language),
    database: db,
    sync: OutboxSyncService(
      db: db,
      server: FakeServer()..online = false,
      network: FakeNetwork(NetworkKind.none),
      photos: PhotoFiles(folder: () async => Directory.systemTemp),
    ),
  );
  return db;
}

final Map<AppRoute, Object> _arguments = <AppRoute, Object>{
  AppRoute.farm: 'one',
  AppRoute.farmMap: 'one',
  AppRoute.borderWay: 'one',
  AppRoute.drawBorder: 'one',
  AppRoute.walkBorder: 'one',
  AppRoute.recordDetails: (kind: WorkKind.water, farmId: 'one'),
  AppRoute.weatherMonth: 'one',
  AppRoute.weatherDay: (farmId: 'one', day: DateTime.now()),
  AppRoute.weatherPlace: 'one',
  AppRoute.nameFarm: (crop: Crop.rice, land: LandKind.low),
};

void main() {
  setUpAll(loadAppFont);
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final AppLanguage language in AppLanguage.values) {
    for (final AppRoute route in AppRoute.values) {
      testWidgets('${route.name} opens in airplane mode in ${language.name}', (
        WidgetTester tester,
      ) async {
        await _open(tester, at: route, arguments: _arguments[route], language: language);
        expect(find.byType(ErrorWidget), findsNothing);
        await tester.stopApp();
      });
    }

    testWidgets('the home page says it quietly in ${language.name}', (WidgetTester tester) async {
      await _open(tester, at: AppRoute.home, language: language);
      final String line = translate(language, noInternet);
      expect(line == noInternet, language == AppLanguage.english);
      expect(stringsKm, contains(noInternet));
      expect(find.textContaining(line), findsOneWidget);
      expect(find.text('Canal'), findsWidgets);
      await tester.stopApp();
    });
  }

  testWidgets('a guest records work, adds a farm and ticks a job without internet', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = await _open(tester, at: AppRoute.join, signedIn: false);
    await tester.tapText('Look around first');
    expect(find.text(noInternet), findsOneWidget);
    expect(find.byType(ImportantFarm), findsOneWidget);

    // Both farms need water and fertilizer. One job is in the card above, and
    // the first one of the list is ticked.
    expect(find.byTooltip('Done', skipOffstage: false), findsNWidgets(3));
    await tester.tap(find.byTooltip('Done').first);
    await tester.settle();
    expect(find.text('Done today'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Not done yet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Not done yet'));
    await tester.settle();
    expect(find.text('Done today'), findsNothing);

    await tester.tapText('I did it');
    await tester.tapText('Save');
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('It is kept on your phone.'), findsOneWidget);
    await tester.tapText('Done');
    expect(find.text('Done today', skipOffstage: false), findsOneWidget);
    expect(await db.select(db.recordRows).get(), hasLength(1));
    await tester.stopApp();
  });

  for (final AppRoute page in <AppRoute>[AppRoute.register, AppRoute.signIn]) {
    testWidgets('${page.name} without internet offers to start without an account', (
      WidgetTester tester,
    ) async {
      await _open(tester, at: page, signedIn: false);
      if (page == AppRoute.register) {
        await tester.tapText('I agree to the rules and the privacy notice.');
      }
      await tester.tapText('Continue with Google');
      expect(find.text('No internet now'), findsOneWidget);
      await tester.tapText('Start without an account');
      expect(find.byType(ImportantFarm), findsOneWidget);
      await tester.stopApp();
    });
  }

  testWidgets('a signed in farmer stays signed in offline', (WidgetTester tester) async {
    await _open(tester, at: AppRoute.splash);
    await tester.settle();
    expect(find.text('Hello, Dara'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('the weather loads by itself when the internet returns', (WidgetTester tester) async {
    final _ChangingSync sync = _ChangingSync();
    final FakeWeather weather = FakeWeather();
    await startApp(tester, sync: sync, weather: weather);
    sync.become(const SyncState(online: false));
    await tester.settle();
    final int before = weather.asked;
    expect(before, greaterThan(0));
    sync.become(const SyncState());
    await tester.settle();
    expect(weather.asked, greaterThan(before));
    await tester.stopApp();
  });

  group('what the farmer sees', () {
    Future<void> show(WidgetTester tester, SyncState state, {AppRoute at = AppRoute.home}) =>
        startApp(tester, at: at, sync: MockSyncService(state));

    testWidgets('records that wait are counted', (WidgetTester tester) async {
      await show(tester, const SyncState(hasAccount: true, connected: true, waiting: 3));
      expect(find.text('3 records will be sent later'), findsOneWidget);
      await tester.stopApp();
    });

    testWidgets('a failure can be tried again', (WidgetTester tester) async {
      const SyncState failed = SyncState(
        hasAccount: true,
        connected: true,
        waiting: 1,
        failed: true,
      );
      final MockSyncService sync = MockSyncService(failed);
      await startApp(tester, sync: sync);
      expect(find.text(notSentYet), findsOneWidget);
      final int before = sync.asked;
      await tester.tapText('Try again');
      expect(sync.asked, before + 1);
      await tester.stopApp();
    });

    testWidgets('a guest with internet sees no line at all', (WidgetTester tester) async {
      await show(tester, const SyncState(waiting: 5));
      expect(find.textContaining('sent later'), findsNothing);
      await tester.stopApp();
    });

    testWidgets('the settings tell the last time and what waits', (WidgetTester tester) async {
      final SyncState state = SyncState(
        hasAccount: true,
        connected: true,
        waiting: 2,
        lastSync: DateTime.now(),
      );
      await show(tester, state, at: AppRoute.settings);
      expect(find.textContaining('Last time:'), findsOneWidget);
      expect(find.text('2', skipOffstage: false), findsOneWidget);
      expect(find.text('Send now', skipOffstage: false), findsOneWidget);
      await tester.stopApp();
    });

    testWidgets('signing out warns when something is not sent', (WidgetTester tester) async {
      await startApp(
        tester,
        at: AppRoute.profile,
        account: _dara,
        sync: MockSyncService(const SyncState(hasAccount: true, connected: true, waiting: 2)),
      );
      await tester.tapText('Sign out');
      expect(find.textContaining('Not everything is saved online yet'), findsOneWidget);
      await tester.stopApp();
    });
  });
}

class _ChangingSync extends MockSyncService {
  final StreamController<SyncState> _states = StreamController<SyncState>.broadcast();

  void become(SyncState next) => _states.add(next);

  @override
  Stream<SyncState> get changes => _states.stream;
}
