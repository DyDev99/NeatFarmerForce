import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/app/app.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/features/account/data/mock_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/places/data/asset_places_repository.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/domain/place_lines.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// Without the real font every letter is a wide square, and pages that fit on
/// a phone would report an overflow in the test.
Future<void> loadAppFont() async {
  final FontLoader loader = FontLoader('KantumruyPro');
  for (final String weight in const <String>['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/KantumruyPro-$weight.ttf'));
  }
  await loader.load();
}

/// The real places, read once and without a second isolate, which a widget
/// test cannot wait for.
class TestPlaces implements PlacesRepository {
  const TestPlaces();

  static final PlaceBook book = PlaceBook.parse((
    File(AssetPlacesRepository.file).readAsStringSync(),
    File(AssetPlacesRepository.boundsFile).readAsStringSync(),
  ));

  @override
  Future<PlaceBook> load() async => book;

  static final PlaceLines sampleLines = PlaceLines.parse(
    File(AssetPlacesRepository.linesFile).readAsStringSync(),
  );

  @override
  Future<PlaceLines> lines() async => sampleLines;
}

/// Starts the whole app with sample data on a phone of [size]. Set [settle] to
/// false for a page with an animation that never ends. With a [database] it is
/// the real app on SQLite instead.
Future<void> startApp(
  WidgetTester tester, {
  AppRoute at = AppRoute.home,
  Object? arguments,
  bool signedIn = true,
  Account account = MockAccountRepository.sample,
  AppSettings settings = const AppSettings(),
  Size size = const Size(390, 844),
  bool settle = true,
  MapSource map = MapSource.picture,
  AppDatabase? database,
  SyncService? sync,
  WeatherRepository? weather,
  VoidCallback? prepare,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  // A finger, not a keyboard: focus marks would change pages between frames.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  await locator.reset();
  addTearDown(locator.reset);
  configureDependencies(
    mode: database == null ? DataMode.mock : DataMode.local,
    database: database,
    places: const TestPlaces(),
    map: map,
    sync: sync,
  );
  if (weather != null) {
    locator
      ..unregister<WeatherRepository>()
      ..registerSingleton<WeatherRepository>(weather);
  }
  prepare?.call();
  await locator<SettingsRepository>().save(settings);
  if (signedIn) {
    await locator<AccountRepository>().save(account);
  }
  await tester.pumpWidget(FarmerApp(firstPage: at, firstArguments: arguments));
  if (settle) {
    await tester.settle();
  } else {
    await tester.pump(const Duration(seconds: 2));
  }
}

extension Steps on WidgetTester {
  /// Sample data answers after a short wait, so time has to pass first.
  Future<void> settle() async {
    await pump(const Duration(seconds: 1));
    await pump(const Duration(seconds: 1));
    await pumpAndSettle();
  }

  /// Leaves the farmer with no farm but [only].
  Future<void> keepOnly(Farm? only) async {
    await runAsync(() async {
      final FarmsRepository farms = locator<FarmsRepository>();
      for (final Farm f in <Farm>[...await farms.watchAll().first]) {
        await farms.remove(f.id);
      }
      if (only != null) {
        await farms.save(only);
      }
    });
    await settle();
  }

  Future<void> tapText(String text) async {
    final Finder button = find.text(text).hitTestable();
    await tap(button.first);
    await settle();
  }

  /// Ends the app, so that no timer is left when the test closes. Closing uses
  /// the real clock: the clock of the test never runs the last steps of it.
  Future<void> stopApp() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 10));
    await runAsync(locator.reset);
    await pump(const Duration(seconds: 10));
  }
}
