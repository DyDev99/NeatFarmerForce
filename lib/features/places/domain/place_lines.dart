import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:nff_farmer_app/core/utilities/geometry.dart';

/// A piece of a border between provinces or districts.
///
/// Points are x and y in turn, as [worldOf] gives them.
class PlaceLine {
  PlaceLine(this.points, {required this.isProvince})
    : left = _edge(points, 0, math.min),
      right = _edge(points, 0, math.max),
      top = _edge(points, 1, math.min),
      bottom = _edge(points, 1, math.max);

  final Float64List points;
  final bool isProvince;
  final double left;
  final double right;
  final double top;
  final double bottom;

  static double _edge(Float64List p, int from, double Function(double, double) pick) {
    double found = p[from];
    for (int i = from + 2; i < p.length; i += 2) {
      found = pick(found, p[i]);
    }
    return found;
  }
}

/// The official borders, only to find one's way. They are read from
/// `assets/geo/kh_geo_boundaries_v1.json` and never mix with the fields that
/// farmers draw.
///
/// The file has all provinces and most districts. Of the communes it has too
/// few to be of use.
class PlaceLines {
  const PlaceLines(this._levels, this._exact);

  factory PlaceLines.parse(String source) {
    final Map<String, Object?> json = jsonDecode(source) as Map<String, Object?>;
    final double scale = (json['scale']! as num).toDouble();
    // Neighbours share the same points. Each side is kept once, and a side of
    // a province is not drawn again for its districts.
    final Set<(int, int)> seen = <(int, int)>{};
    final List<List<int>> provinces = _sidesOf(json['provinces'], seen);
    final List<List<int>> districts = _sidesOf(json['districts'], seen);
    List<PlaceLine> lines(double tolerance) => <PlaceLine>[
      for (final (List<List<int>> part, bool isProvince) in <(List<List<int>>, bool)>[
        (provinces, true),
        (districts, false),
      ])
        for (final List<int> line in part)
          PlaceLine(_onWorld(line, scale, tolerance), isProvince: isProvince),
    ];
    return PlaceLines(<int, List<PlaceLine>>{
      for (final int zoom in const <int>[8, 10, 12, 14])
        zoom: lines(1.5 / (256 * math.pow(2, zoom))),
    }, lines(0));
  }

  /// Fewer points for maps from further away, by the zoom they are good for.
  final Map<int, List<PlaceLine>> _levels;
  final List<PlaceLine> _exact;

  List<PlaceLine> at(double zoom) {
    for (final MapEntry<int, List<PlaceLine>> level in _levels.entries) {
      if (zoom <= level.key) {
        return level.value;
      }
    }
    return _exact;
  }

  /// A point as one number: 26 bits are enough for 180 degrees.
  static const int _bits = 26;

  static List<List<int>> _sidesOf(Object? places, Set<(int, int)> seen) {
    final List<List<int>> lines = <List<int>>[];
    for (final Object? place in places! as List<Object?>) {
      for (final Object? ring in (place! as Map<String, Object?>)['r']! as List<Object?>) {
        // Longitude and latitude in turn. After the first, steps from the last.
        final List<Object?> steps = ring! as List<Object?>;
        int x = 0;
        int y = 0;
        int? last;
        List<int>? line;
        for (int i = 0; i + 1 < steps.length; i += 2) {
          x += steps[i]! as int;
          y += steps[i + 1]! as int;
          final int here = (x << _bits) | y;
          if (last != null && last != here) {
            if (seen.add(last < here ? (last, here) : (here, last))) {
              if (line == null) {
                line = <int>[last];
                lines.add(line);
              }
              line.add(here);
            } else {
              line = null;
            }
          }
          last = here;
        }
      }
    }
    return lines;
  }

  static Float64List _onWorld(List<int> line, double scale, double tolerance) {
    final List<double> out = <double>[];
    for (final (int i, int p) in line.indexed) {
      final (double x, double y) = worldOf(
        MapPoint((p & ((1 << _bits) - 1)) / scale, (p >> _bits) / scale),
      );
      final bool isEnd = i == 0 || i == line.length - 1;
      if (isEnd ||
          (x - out[out.length - 2]).abs() > tolerance ||
          (y - out.last).abs() > tolerance) {
        out
          ..add(x)
          ..add(y);
      }
    }
    return Float64List.fromList(out);
  }
}
