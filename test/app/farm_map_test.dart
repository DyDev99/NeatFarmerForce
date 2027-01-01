import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/draw_border_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/place_lines_layer.dart';
import 'package:nff_farmer_app/features/places/domain/place_lines.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';

import '../support/test_app.dart';

const String _khmer =
    'ផែនទីនេះត្រូវបានបង្កើតឡើងដើម្បីជួយកសិករកំណត់ទីតាំង និងសម្គាល់ទីតាំងដីស្រែ ឬដីកសិកម្មរបស់ខ្លួន។ '
    'ព្រំប្រទល់ដែលបង្ហាញនៅលើផែនទីនេះ គឺសម្រាប់ជាឯកសារយោង និងការរៀបចំការងារកសិកម្មប៉ុណ្ណោះ។ '
    'វាមិនមែនជាព្រំប្រទល់រដ្ឋបាលផ្លូវការ ឬជាភស្តុតាងបញ្ជាក់ពីកម្មសិទ្ធិដីធ្លីឡើយ។';

Farm _farm(String name, {MapPoint? position}) => Farm(
  id: name,
  name: name,
  crop: Crop.corn,
  land: LandKind.red,
  hectares: 1,
  position: position,
);

void main() {
  setUpAll(loadAppFont);

  for (final (AppRoute route, Object? argument) in const <(AppRoute, Object?)>[
    (AppRoute.allFarmsMap, null),
    (AppRoute.farmMap, 'canal'),
    (AppRoute.drawBorder, null),
    (AppRoute.walkBorder, null),
  ]) {
    testWidgets('${route.name} explains itself behind the info button', (
      WidgetTester tester,
    ) async {
      await startApp(
        tester,
        at: route,
        arguments: argument,
        size: const Size(320, 640),
        settings: const AppSettings(language: AppLanguage.khmer, letterSize: LetterSize.large),
      );
      await tester.tap(find.byTooltip('អំពីផែនទីនេះ'));
      await tester.settle();
      expect(find.text(_khmer), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tapText('បិទ');
      expect(find.text(_khmer), findsNothing);
      await tester.stopApp();
    });
  }

  testWidgets('a farm with only a place has a pin, and one without says so', (
    WidgetTester tester,
  ) async {
    await startApp(tester, at: AppRoute.allFarmsMap);
    expect(find.byType(CropPin), findsNWidgets(3));
    await tester.keepOnly(_farm('Hill', position: const MapPoint(11, 105)));
    await tester.runAsync(() => locator<FarmsRepository>().save(_farm('Lost')));
    await tester.settle();
    expect(find.byType(CropPin), findsOneWidget);
    expect(find.byType(BorderShape), findsNothing);
    expect(find.text('Farm place'), findsOneWidget);
    expect(find.text('No border yet'), findsOneWidget);
    await tester.tapText('Put Lost on the map');
    expect(find.text('Mark your land'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('a tap on a field opens its farm, a tap beside it nothing', (
    WidgetTester tester,
  ) async {
    await startApp(tester, at: AppRoute.allFarmsMap);
    final FarmMapState map = tester.state<FarmMapState>(find.byType(FarmMap));
    final List<Offset> corners = tester
        .widgetList<BorderShape>(find.byType(BorderShape))
        .first
        .painter
        .corners;
    final Offset zero = tester.getTopLeft(find.byType(FarmMap));
    await tester.tapAt(zero + corners.first - const Offset(12, 12));
    await tester.settle();
    expect(find.byType(FarmMap), findsOneWidget);
    expect(find.text('What you did'), findsNothing);
    map.zoomBy(1.5);
    await tester.settle();
    final List<Offset> near = tester
        .widgetList<BorderShape>(find.byType(BorderShape))
        .first
        .painter
        .corners;
    final Offset middle = near.reduce((Offset a, Offset b) => a + b) / near.length.toDouble();
    await tester.tapAt(zero + Offset.lerp(near[2], middle, .2)!);
    await tester.settle();
    expect(find.text('What you did'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('"All my farms" comes back to the farms', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.allFarmsMap);
    final FarmMapState map = tester.state<FarmMapState>(find.byType(FarmMap));
    map.moveTo(const MapPoint(13, 103), zoom: 9);
    await tester.settle();
    expect(find.byType(CropPin), findsNothing);
    await tester.tapText('All my farms');
    expect(find.byType(CropPin), findsNWidgets(3));
    await tester.stopApp();
  });

  testWidgets('district lines come only when the farmer wants them', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.allFarmsMap);
    expect(find.byType(PlaceLinesLayer), findsNothing);
    await tester.tapText('District lines');
    expect(find.byType(PlaceLinesLayer), findsOneWidget);
    expect(find.text('Province and district lines'), findsOneWidget);
    await tester.tapText('District lines');
    expect(find.byType(PlaceLinesLayer), findsNothing);
    await tester.stopApp();
  });

  testWidgets('a finished border gets a new corner, other fields stay in sight', (
    WidgetTester tester,
  ) async {
    await startApp(tester, at: AppRoute.farmMap, arguments: 'canal');
    await tester.tapText('Change the border');
    await tester.tapText('Draw it on the map');
    expect(find.text('4 corners'), findsOneWidget);
    await tester.tap(find.byType(NewCornerHandle).first);
    await tester.settle();
    expect(find.text('5 corners'), findsOneWidget);
    await tester.tapText('Undo');
    expect(find.text('4 corners'), findsOneWidget);
    tester.state<FarmMapState>(find.byType(FarmMap)).zoomBy(-1.5);
    await tester.settle();
    expect(find.byType(FieldName), findsWidgets);
    await tester.stopApp();
  });

  test('inside and outside of a border', () {
    const List<MapPoint> field = <MapPoint>[
      MapPoint(11, 105),
      MapPoint(11, 105.1),
      MapPoint(11.1, 105.1),
      MapPoint(11.1, 105),
    ];
    expect(isInside(const MapPoint(11.05, 105.05), field), isTrue);
    expect(isInside(const MapPoint(11.05, 105.11), field), isFalse);
    expect(isInside(const MapPoint(10.99, 105.05), field), isFalse);
  });

  group('official lines', () {
    final PlaceLines lines = TestPlaces.sampleLines;
    int points(double zoom) =>
        lines.at(zoom).fold(0, (int n, PlaceLine l) => n + l.points.length ~/ 2);

    test('lie in Cambodia, and have fewer points from further away', () {
      final (double west, double north) = worldOf(const MapPoint(14.8, 102.2));
      final (double east, double south) = worldOf(const MapPoint(9.2, 107.8));
      for (final PlaceLine l in lines.at(20)) {
        expect(l.left, greaterThan(west));
        expect(l.right, lessThan(east));
        expect(l.top, greaterThan(north));
        expect(l.bottom, lessThan(south));
      }
      expect(points(7), lessThan(points(12) ~/ 3));
      expect(points(12), lessThan(points(20)));
    });

    test('a border of two neighbours is there once', () {
      final Set<(double, double, double, double)> sides = <(double, double, double, double)>{};
      for (final PlaceLine l in lines.at(20)) {
        for (int i = 0; i + 3 < l.points.length; i += 2) {
          final (double, double) a = (l.points[i], l.points[i + 1]);
          final (double, double) b = (l.points[i + 2], l.points[i + 3]);
          expect(sides.contains((b.$1, b.$2, a.$1, a.$2)), isFalse);
          expect(sides.add((a.$1, a.$2, b.$1, b.$2)), isTrue);
        }
      }
    });
  });
}
