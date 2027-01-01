import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/app/app_shell.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/localization/strings_km.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/places/data/asset_places_repository.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/shared/shared.dart';

import '../support/test_app.dart';

void main() {
  setUpAll(loadAppFont);
  final PlaceBook book = TestPlaces.book;

  test('every place down to the commune has smaller places in it', () {
    void check(Place place) {
      if (place.code.length < PlaceLevel.village.codeLength) {
        expect(book.inside(place.code), isNotEmpty, reason: place.code);
        book.inside(place.code).forEach(check);
      }
    }

    expect(book.inside(''), hasLength(25));
    book.inside('').forEach(check);
  });

  test('the map knows where every place lies', () {
    expect(book.areaOf(''), isNull);
    void check(Place place, List<MapPoint> province) {
      final List<MapPoint>? area = book.areaOf(place.code);
      expect(area, isNotNull, reason: place.code);
      final MapPoint middle = centerOf(area!);
      expect(middle.latitude, inInclusiveRange(province[0].latitude, province[1].latitude));
      expect(middle.longitude, inInclusiveRange(province[0].longitude, province[1].longitude));
      if (place.code.length < PlaceLevel.commune.codeLength) {
        for (final Place inside in book.inside(place.code)) {
          check(inside, province);
        }
      }
    }

    for (final Place p in book.inside('')) {
      check(p, book.areaOf(p.code)!);
    }
  });

  test('every kind of place has a Khmer word', () {
    final Set<String> words = <String>{
      for (final PlaceLevel level in PlaceLevel.values) level.label,
      for (final Place p in book.inside(''))
        for (final Place d in book.inside(p.code)) ...<String>[
          d.unit!,
          for (final Place c in book.inside(d.code)) c.unit!,
        ],
    };
    expect(words.where((String w) => !stringsKm.containsKey(w)), isEmpty);
  });

  testWidgets('the places come with the app', (WidgetTester tester) async {
    final ByteData data = await rootBundle.load(AssetPlacesRepository.file);
    expect(data.lengthInBytes, greaterThan(0));
  });

  Finder field(int level) => find.byType(AppSearchableDropdown<String>).at(level);

  Future<void> pick(WidgetTester tester, int level, Place place) async {
    await tester.ensureVisible(field(level));
    await tester.settle();
    await tester.tap(find.descendant(of: field(level), matching: find.byType(InkWell)));
    await tester.settle();
    await tester.enterText(find.byType(TextField).last, place.english);
    await tester.settle();
    await tester.tap(find.widgetWithText(ListTile, place.english).first);
    await tester.settle();
  }

  testWidgets('someone new chooses a village step by step', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.aboutYou);
    expect(find.byType(AppSearchableDropdown<String>), findsOneWidget);
    String code = '';
    for (int level = 0; level < 4; level++) {
      final Place place = book.inside(code).first;
      await pick(tester, level, place);
      code = place.code;
    }
    await tester.tapText('Go on');
    expect((await locator<AccountRepository>().current())!.placeCode, code);
    await tester.stopApp();
  });

  testWidgets('another province clears the district, the same one does not', (
    WidgetTester tester,
  ) async {
    await startApp(tester, at: AppRoute.editProfile);
    final Place takeo = book.find('21')!;
    final Place district = book.inside('21').first;
    await pick(tester, 1, district);
    expect(find.text(district.english), findsOneWidget);

    await pick(tester, 0, takeo);
    expect(find.text(district.english), findsOneWidget);

    await pick(tester, 0, book.find('12')!);
    expect(find.text(district.english), findsNothing);
    expect(find.text('Khan'), findsOneWidget);
    await tester.tapText('Save');
    expect((await locator<AccountRepository>().current())!.placeCode, '12');
    await tester.stopApp();
  });

  testWidgets('places show in Khmer', (WidgetTester tester) async {
    await startApp(
      tester,
      at: AppRoute.editProfile,
      settings: const AppSettings(language: AppLanguage.khmer),
    );
    expect(find.text('តាកែវ'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('the weather shows the full name of the village', (WidgetTester tester) async {
    for (final (AppLanguage language, String code, String name) in <(AppLanguage, String, String)>[
      (
        AppLanguage.english,
        '01020101',
        'Ou Thum Village, Banteay Neang Commune, Mongkol Borei District, Banteay Meanchey Province',
      ),
      (AppLanguage.english, '1201', 'Chamkar Mon Khan, Phnom Penh'),
      (AppLanguage.chinese, '01020101', '班迭棉吉省 Mongkol Borei县 Banteay Neang乡 Ou Thum村'),
      (AppLanguage.chinese, '1201', '金边 Chamkar Mon区'),
      (AppLanguage.khmer, '01020101', 'ភូមិអូរធំ ឃុំបន្ទាយនាង ស្រុកមង្គលបូរី ខេត្តបន្ទាយមានជ័យ'),
    ]) {
      await startApp(
        tester,
        arguments: AppTab.weather,
        size: const Size(320, 640),
        settings: AppSettings(language: language, letterSize: LetterSize.large),
        account: Account(name: 'Dara', placeCode: code),
      );
      // The sample farms lie somewhere else.
      expect(find.textContaining(name), findsNothing);
      final MapPoint home = centerOf(book.areaOf(code)!);
      for (final Farm? farm in <Farm?>[
        null,
        Farm(
          id: 'new',
          name: 'New field',
          crop: Crop.corn,
          land: LandKind.red,
          hectares: 1,
          position: home,
        ),
      ]) {
        await tester.keepOnly(farm);
        expect(find.textContaining(name), findsOneWidget);
      }
      await tester.stopApp();
    }
  });

  testWidgets('the map goes to the commune that is chosen', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.drawBorder);
    Future<void> choose(String button, Place place) async {
      await tester.tapText(button);
      await tester.enterText(find.byType(TextField).last, place.english);
      await tester.settle();
      await tester.tap(find.widgetWithText(ListTile, place.english).first);
      await tester.settle();
    }

    final Place district = book.inside('21').first;
    final Place commune = book.inside(district.code).first;
    final FarmMapState map = tester.state<FarmMapState>(find.byType(FarmMap));
    await choose('Province', book.find('21')!);
    final double far = map.view.zoom;
    await choose('District', district);
    final double zoom = map.view.zoom;
    expect(zoom, greaterThan(far));
    await choose('Commune', commune);
    final MapPoint moved = map.view.center;
    expect(map.view.zoom, greaterThan(zoom));
    expect(moved.distanceTo(centerOf(book.areaOf(commune.code)!)), lessThan(1));
    await tester.stopApp();
  });
}
