import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A place on the earth, in degrees.
class MapPoint extends Equatable {
  const MapPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// Metres in one degree here, on the WGS84 globe that GPS uses.
  double get _northMetres {
    final double a = latitude * math.pi / 180;
    return 111132.92 - 559.82 * math.cos(2 * a) + 1.175 * math.cos(4 * a);
  }

  double get _eastMetres {
    final double a = latitude * math.pi / 180;
    return 111412.84 * math.cos(a) - 93.5 * math.cos(3 * a);
  }

  /// Metres east and south of [origin]. Flat, which is right for one farm.
  (double east, double south) metresFrom(MapPoint origin) => (
    (longitude - origin.longitude) * origin._eastMetres,
    (origin.latitude - latitude) * origin._northMetres,
  );

  double distanceTo(MapPoint other) {
    final (double east, double south) = other.metresFrom(this);
    return math.sqrt(east * east + south * south);
  }

  MapPoint moved({double east = 0, double south = 0}) =>
      MapPoint(latitude - south / _northMetres, longitude + east / _eastMetres);

  @override
  List<Object?> get props => <Object?>[latitude, longitude];
}

/// Where [p] lies on a flat world that is 1 wide and 1 high, as web maps do it.
(double x, double y) worldOf(MapPoint p) {
  final double s = math.sin(p.latitude * math.pi / 180);
  return (p.longitude / 360 + .5, .5 - math.log((1 + s) / (1 - s)) / (4 * math.pi));
}

/// Does [point] lie inside a closed border?
bool isInside(MapPoint point, List<MapPoint> border) {
  bool inside = false;
  for (int i = 0; i < border.length; i++) {
    final MapPoint a = border[i];
    final MapPoint b = border[(i + 1) % border.length];
    if (a.latitude > point.latitude != b.latitude > point.latitude &&
        point.longitude <
            a.longitude +
                (point.latitude - a.latitude) /
                    (b.latitude - a.latitude) *
                    (b.longitude - a.longitude)) {
      inside = !inside;
    }
  }
  return inside;
}

/// Area inside a border, by the shoelace formula. Zero below three corners.
double polygonHectares(List<MapPoint> border) {
  if (border.length < 3) {
    return 0;
  }
  double sum = 0;
  for (int i = 0; i < border.length; i++) {
    final (double ax, double ay) = border[i].metresFrom(border.first);
    final (double bx, double by) = border[(i + 1) % border.length].metresFrom(border.first);
    sum += ax * by - bx * ay;
  }
  return sum.abs() / 2 / 10000;
}

/// Do two sides of a closed border cross? Then its area means nothing.
bool sidesCross(List<MapPoint> border) {
  double turn(MapPoint a, MapPoint b, MapPoint c) =>
      (b.longitude - a.longitude) * (c.latitude - a.latitude) -
      (b.latitude - a.latitude) * (c.longitude - a.longitude);
  final int n = border.length;
  for (int i = 0; i < n; i++) {
    for (int j = i + 2; j < n; j++) {
      if (i == 0 && j == n - 1) {
        continue; // These two share the first corner.
      }
      final MapPoint a = border[i];
      final MapPoint b = border[i + 1];
      final MapPoint c = border[j];
      final MapPoint d = border[(j + 1) % n];
      if (turn(a, b, c) * turn(a, b, d) < 0 && turn(c, d, a) * turn(c, d, b) < 0) {
        return true;
      }
    }
  }
  return false;
}

/// Length of each side in metres. The last side goes back to the first corner.
List<double> sideLengths(List<MapPoint> border) => <double>[
  for (int i = 0; i < border.length; i++) border[i].distanceTo(border[(i + 1) % border.length]),
];

MapPoint centerOf(List<MapPoint> border) => MapPoint(
  border.fold<double>(0, (double s, MapPoint p) => s + p.latitude) / border.length,
  border.fold<double>(0, (double s, MapPoint p) => s + p.longitude) / border.length,
);
