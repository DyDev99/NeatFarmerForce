import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/app/app.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/features/account/data/mock_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/places/data/asset_places_repository.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';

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
}

/// Starts the whole app with sample data on a phone of [size]. Set [settle] to
/// false for a page with an animation that never ends.
Future<void> startApp(
  WidgetTester tester, {
  AppRoute at = AppRoute.home,
  Object? arguments,
  bool signedIn = true,
  AppSettings settings = const AppSettings(),
  Size size = const Size(390, 844),
  bool settle = true,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  // A finger, not a keyboard: focus marks would change pages between frames.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  await locator.reset();
  addTearDown(locator.reset);
  configureDependencies(places: const TestPlaces());
  await locator<SettingsRepository>().save(settings);
  if (signedIn) {
    await locator<AccountRepository>().save(MockAccountRepository.sample);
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

  Future<void> tapText(String text) async {
    final Finder button = find.text(text).hitTestable();
    await tap(button.first);
    await settle();
  }

  /// Ends the app, so that no message timer is left when the test closes.
  Future<void> stopApp() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 10));
  }
}
