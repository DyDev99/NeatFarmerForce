import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';

import '../support/ground.dart';

void main() {
  final List<MapPoint> hectare = <MapPoint>[at(0, 0), at(100, 0), at(100, 100), at(0, 100)];

  test('100 m by 100 m is one hectare, in both directions', () {
    expect(polygonHectares(hectare), closeTo(1, .001));
    expect(polygonHectares(hectare.reversed.toList()), closeTo(1, .001));
  });

  test('crossing lines are found', () {
    expect(sidesCross(hectare), isFalse);
    expect(sidesCross(hectare.sublist(0, 3)), isFalse);
    expect(sidesCross(<MapPoint>[hectare[0], hectare[2], hectare[1], hectare[3]]), isTrue);
    // A corner that points inwards is fine.
    expect(sidesCross(<MapPoint>[...hectare, at(40, 50)]), isFalse);
  });

  test('two corners have no area', () {
    expect(polygonHectares(hectare.sublist(0, 2)), 0);
    expect(polygonHectares(const <MapPoint>[]), 0);
  });

  test('sides include the way back to the first corner', () {
    expect(sideLengths(hectare), everyElement(closeTo(100, .05)));
  });

  test('the pin stands in the middle', () {
    expect(centerOf(hectare).distanceTo(at(50, 50)), lessThan(.05));
  });

  test('one degree is as long as on the globe of GPS', () {
    // Published WGS84 lengths at the equator.
    expect(const MapPoint(-.5, 104).distanceTo(const MapPoint(.5, 104)), closeTo(110574, 5));
    expect(const MapPoint(0, 104).distanceTo(const MapPoint(0, 105)), closeTo(111320, 5));
  });

  group('the view of the map', () {
    const MapView view = MapView(
      size: Size(390, 500),
      center: MapPoint(11, 104.8),
      zoom: 18,
      padding: EdgeInsets.only(left: 100, bottom: 28),
    );

    test('puts its center in the middle of the free part', () {
      expect(view.toScreen(view.center), const Offset(245, 236));
    });

    test('finds the way back from the screen to the ground', () {
      final MapPoint p = view.toGround(const Offset(30, 410));
      expect((view.toScreen(p) - const Offset(30, 410)).distance, lessThan(.01));
    });

    test('fits a whole border', () {
      final (MapPoint center, double zoom) = MapView.fit(hectare, area: const Size(200, 300));
      final MapView fitted = MapView(size: const Size(200, 300), center: center, zoom: zoom);
      expect(fitted.toScreen(hectare[0]).dx, closeTo(0, .5));
      expect(fitted.toScreen(hectare[1]).dx, closeTo(200, .5));
    });
  });
}
