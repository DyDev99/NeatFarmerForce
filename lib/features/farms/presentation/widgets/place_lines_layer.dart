import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/places/domain/place_lines.dart';

/// Province and district lines: thin white dashes without a fill, so that
/// nobody takes them for a field.
class PlaceLinesLayer extends StatelessWidget {
  const PlaceLinesLayer({required this.lines, required this.view, super.key});

  final PlaceLines lines;
  final MapView view;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: PlaceLinesPainter(lines, view))),
  );
}

class PlaceLinesPainter extends CustomPainter {
  const PlaceLinesPainter(this.lines, this.view);

  final PlaceLines lines;
  final MapView view;

  /// From further away the districts would only cover the map.
  static const double _districtsFrom = 9;

  @override
  void paint(Canvas canvas, Size size) {
    // Worked out once: there can be thousands of points.
    final Offset origin = view.fromWorld(0, 0);
    final double world = view.fromWorld(1, 0).dx - origin.dx;
    final List<Offset> provinces = <Offset>[];
    final List<Offset> districts = <Offset>[];
    final Rect area = (Offset.zero & size).inflate(8);
    final Offset corner = view.toWorld(area.topLeft);
    final Offset far = view.toWorld(area.bottomRight);
    for (final PlaceLine line in lines.at(view.zoom)) {
      if (line.right < corner.dx ||
          line.left > far.dx ||
          line.bottom < corner.dy ||
          line.top > far.dy ||
          (!line.isProvince && view.zoom < _districtsFrom)) {
        continue;
      }
      _dash(
        line,
        area,
        line.isProvince ? provinces : districts,
        dash: line.isProvince ? 12 : 5,
        toScreen: (double x, double y) => Offset(x * world + origin.dx, y * world + origin.dy),
      );
    }
    void draw(List<Offset> dashes, double width) {
      final Paint paint = Paint()..strokeCap = StrokeCap.round;
      canvas
        ..drawPoints(
          PointMode.lines,
          dashes,
          paint
            ..color = const Color(0x8C000000)
            ..strokeWidth = width + 2,
        )
        ..drawPoints(
          PointMode.lines,
          dashes,
          paint
            ..color = Colors.white
            ..strokeWidth = width,
        );
    }

    draw(districts, 1.5);
    draw(provinces, 2.5);
  }

  /// Adds start and end of each dash that lies in [area].
  static void _dash(
    PlaceLine line,
    Rect area,
    List<Offset> out, {
    required double dash,
    required Offset Function(double x, double y) toScreen,
  }) {
    final double step = dash * 2;
    double along = 0;
    Offset a = toScreen(line.points[0], line.points[1]);
    for (int i = 2; i < line.points.length; i += 2) {
      final Offset b = toScreen(line.points[i], line.points[i + 1]);
      final double length = (b - a).distance;
      final bool near =
          math.max(a.dx, b.dx) >= area.left &&
          math.min(a.dx, b.dx) <= area.right &&
          math.max(a.dy, b.dy) >= area.top &&
          math.min(a.dy, b.dy) <= area.bottom;
      if (near && length > 0) {
        final Offset unit = (b - a) / length;
        // The dashes that began before this side go on in it.
        for (double at = -(along % step); at < length; at += step) {
          final double from = math.max(0, at);
          final double to = math.min(length, at + dash);
          if (to > from) {
            out
              ..add(a + unit * from)
              ..add(a + unit * to);
          }
        }
      }
      along += length;
      a = b;
    }
  }

  @override
  bool shouldRepaint(PlaceLinesPainter old) => old.lines != lines || !old.view.sameAs(view);
}
