import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';

import '../support/test_app.dart';

/// The map of Android. The photos do not load in a test, all else is real.
void main() {
  setUpAll(loadAppFont);

  testWidgets('tapped corners stay on their place while the map moves', (
    WidgetTester tester,
  ) async {
    await startApp(tester, at: AppRoute.drawBorder, map: MapSource.satellite);
    final FarmMapState map = tester.state<FarmMapState>(find.byType(FarmMap));
    map.moveTo(const MapPoint(11, 104.8), zoom: 18);
    await tester.settle();
    expect(map.view.center.distanceTo(const MapPoint(11, 104.8)), lessThan(.1));
    expect(map.view.zoom, 18);

    final Rect area = tester.getRect(find.byType(FarmMap));
    final Offset middle = area.topLeft + map.view.toScreen(map.view.center);
    for (final Offset step in const <Offset>[
      Offset(-90, -90),
      Offset(90, -90),
      Offset(90, 90),
      Offset(-90, 90),
    ]) {
      await tester.tapAt(middle + step);
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('4 corners'), findsOneWidget);
    final List<Offset> before = tester
        .widgetList<BorderShape>(find.byType(BorderShape))
        .first
        .painter
        .corners;
    expect((before.first - (middle - area.topLeft + const Offset(-90, -90))).distance, lessThan(1));

    final MapPoint center = map.view.center;
    await tester.dragFrom(middle, const Offset(60, 40));
    await tester.settle();
    expect(map.view.center.distanceTo(center), greaterThan(10));
    final List<Offset> after = tester
        .widgetList<BorderShape>(find.byType(BorderShape))
        .first
        .painter
        .corners;
    expect((after[1] - after[0]).distance, closeTo((before[1] - before[0]).distance, .5));
    await tester.stopApp();
  });
}
