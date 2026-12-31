import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart' as google;

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What lies under the border: Google's photos from above, or one sample
/// picture where Google Maps is not set up, such as in tests.
enum MapSource { google, picture }

/// Turns places on the earth into points on the screen and back, the same way
/// as Google Maps does.
@immutable
class MapView {
  const MapView({
    required this.size,
    required this.center,
    required this.zoom,
    this.padding = EdgeInsets.zero,
  });

  final Size size;

  /// The place in the middle of the part that [padding] leaves free.
  final MapPoint center;
  final double zoom;
  final EdgeInsets padding;

  /// The whole world is 256 points wide at zoom 0 and doubles with each step.
  static (double, double) _onWorld(MapPoint p) {
    final double s = math.sin(p.latitude * math.pi / 180);
    return (p.longitude / 360 + .5, .5 - math.log((1 + s) / (1 - s)) / (4 * math.pi));
  }

  double get _world => 256 * math.pow(2, zoom).toDouble();
  Offset get _middle => padding.deflateRect(Offset.zero & size).center;

  Offset toScreen(MapPoint p) {
    final (double x, double y) = _onWorld(p);
    final (double cx, double cy) = _onWorld(center);
    return Offset((x - cx) * _world, (y - cy) * _world) + _middle;
  }

  MapPoint toGround(Offset o) {
    final (double cx, double cy) = _onWorld(center);
    final Offset d = (o - _middle) / _world;
    final double n = math.pi * (1 - 2 * (cy + d.dy));
    return MapPoint(
      math.atan((math.exp(n) - math.exp(-n)) / 2) * 180 / math.pi,
      (cx + d.dx - .5) * 360,
    );
  }

  /// Where to look, and how close, to see all [points] in [area].
  static (MapPoint center, double zoom) fit(
    List<MapPoint> points, {
    required Size area,
    double maxZoom = 19,
  }) {
    double low(double Function(MapPoint) f) => points.map(f).reduce(math.min);
    double high(double Function(MapPoint) f) => points.map(f).reduce(math.max);
    final MapPoint a = MapPoint(high((MapPoint p) => p.latitude), low((MapPoint p) => p.longitude));
    final MapPoint b = MapPoint(low((MapPoint p) => p.latitude), high((MapPoint p) => p.longitude));
    final (double ax, double ay) = _onWorld(a);
    final (double bx, double by) = _onWorld(b);
    final double share = math.max((bx - ax) * 256 / area.width, (by - ay) * 256 / area.height);
    return (
      centerOf(<MapPoint>[a, b]),
      share == 0 ? maxZoom : math.min(maxZoom, -math.log(share) / math.ln2),
    );
  }
}

/// The land from above, with anything drawn on top of it.
class FarmMap extends StatefulWidget {
  const FarmMap({
    required this.center,
    required this.zoom,
    required this.overlay,
    super.key,
    this.padding = EdgeInsets.zero,
    this.interactive = false,
    this.onTap,
    this.onMoved,
    this.source,
  });

  /// The map follows when one of these two changes.
  final MapPoint center;
  final double zoom;
  final List<Widget> Function(BuildContext context, MapView view) overlay;

  /// Covered edges. Google's name stays outside them, as its terms ask.
  final EdgeInsets padding;

  /// Can the farmer move the map?
  final bool interactive;
  final void Function(MapPoint point, MapView view)? onTap;
  final ValueChanged<MapView>? onMoved;

  /// The source of the whole app when null.
  final MapSource? source;

  static FarmMapState of(BuildContext context) => context.findAncestorStateOfType<FarmMapState>()!;

  @override
  State<FarmMap> createState() => FarmMapState();
}

class FarmMapState extends State<FarmMap> {
  late MapPoint _center = widget.center;
  late double _zoom = widget.zoom;
  late final MapSource _source = widget.source ?? locator<MapSource>();
  google.GoogleMapController? _controller;
  MapPoint? _me;
  Size _size = Size.zero;

  /// What the map shows now.
  MapView get view => MapView(size: _size, center: _center, zoom: _zoom, padding: widget.padding);

  @override
  void didUpdateWidget(FarmMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.center != oldWidget.center || widget.zoom != oldWidget.zoom) {
      moveTo(widget.center, zoom: widget.zoom == oldWidget.zoom ? null : widget.zoom);
    }
  }

  void moveTo(MapPoint center, {double? zoom}) {
    if (_source == MapSource.google) {
      _controller?.animateCamera(google.CameraUpdate.newLatLngZoom(_latLng(center), zoom ?? _zoom));
    } else {
      _moved(center, zoom ?? _zoom);
    }
  }

  /// Shows all of [points], such as the corners of a commune.
  void showAll(List<MapPoint> points) {
    final (MapPoint center, double zoom) = MapView.fit(
      points,
      area: widget.padding.deflateSize(_size),
    );
    moveTo(center, zoom: zoom);
  }

  void zoomBy(double steps) => moveTo(_center, zoom: _zoom + steps);

  /// Marks where the farmer is and goes there.
  void showMe(MapPoint point) {
    setState(() => _me = point);
    moveTo(point, zoom: math.max(_zoom, 17));
  }

  void _moved(MapPoint center, double zoom) {
    setState(() {
      _center = center;
      _zoom = zoom;
    });
    widget.onMoved?.call(view);
  }

  static google.LatLng _latLng(MapPoint p) => google.LatLng(p.latitude, p.longitude);

  Widget _google() => google.GoogleMap(
    initialCameraPosition: google.CameraPosition(target: _latLng(_center), zoom: _zoom),
    mapType: google.MapType.hybrid,
    padding: widget.padding,
    // The border is drawn by the app, for a map that looks straight down.
    rotateGesturesEnabled: false,
    tiltGesturesEnabled: false,
    scrollGesturesEnabled: widget.interactive,
    zoomGesturesEnabled: widget.interactive,
    myLocationButtonEnabled: false,
    zoomControlsEnabled: false,
    mapToolbarEnabled: false,
    compassEnabled: false,
    onMapCreated: (google.GoogleMapController c) {
      _controller = c;
      // The page may have asked for another place while the map was made.
      moveTo(_center, zoom: _zoom);
    },
    onCameraMove: (google.CameraPosition p) =>
        _moved(MapPoint(p.target.latitude, p.target.longitude), p.zoom),
    onTap: (google.LatLng p) => widget.onTap?.call(MapPoint(p.latitude, p.longitude), view),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      _size = box.biggest;
      final MapView view = this.view;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (_source == MapSource.google)
              widget.interactive ? _google() : IgnorePointer(child: _google())
            else
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: widget.onTap == null
                    ? null
                    : (TapUpDetails d) => widget.onTap!(view.toGround(d.localPosition), view),
                child: _Ground(view: view),
              ),
            if (_me != null) _MeDot(at: view.toScreen(_me!)),
            ...widget.overlay(context, view),
          ],
        ),
      );
    },
  );
}

/// Where I am, closer, further. Stands on the right side of a map that the
/// farmer can move.
class MapButtons extends StatefulWidget {
  const MapButtons({super.key, this.top = 16});

  final double top;

  @override
  State<MapButtons> createState() => _MapButtonsState();
}

class _MapButtonsState extends State<MapButtons> {
  bool _busy = false;

  Future<void> _locate() async {
    final FarmMapState map = FarmMap.of(context);
    setState(() => _busy = true);
    LocationProblem? problem;
    try {
      final LocationFix fix = await locator<PhoneLocation>().watch().first.timeout(
        const Duration(seconds: 20),
      );
      if (map.mounted) {
        map.showMe(fix.point);
      }
    } on LocationProblem catch (e) {
      problem = e;
    } on Object {
      problem = LocationProblem.notFound;
    }
    if (mounted) {
      setState(() => _busy = false);
      if (problem != null) {
        AppToast.error(context, context.tr(problem.message));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Positioned(
    right: 16,
    top: widget.top,
    child: Column(
      spacing: AppSpacing.xs,
      children: <Widget>[
        RoundIconButton(
          icon: AppIcons.locate,
          label: context.tr('Show where I am'),
          onPressed: _busy ? null : _locate,
        ),
        RoundIconButton(
          icon: AppIcons.add,
          label: context.tr('Closer'),
          onPressed: () => FarmMap.of(context).zoomBy(1),
        ),
        RoundIconButton(
          icon: AppIcons.less,
          label: context.tr('Further away'),
          onPressed: () => FarmMap.of(context).zoomBy(-1),
        ),
      ],
    ),
  );
}

class _MeDot extends StatelessWidget {
  const _MeDot({required this.at});

  final Offset at;

  @override
  Widget build(BuildContext context) => Positioned(
    left: at.dx - 11,
    top: at.dy - 11,
    child: IgnorePointer(
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: const Color(0xFF1A73E8),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
      ),
    ),
  );
}

/// The sample picture, 480 metres wide. Past its edge it goes on mirrored.
class _Ground extends StatelessWidget {
  const _Ground({required this.view});

  final MapView view;

  static const double _metres = 480;

  @override
  Widget build(BuildContext context) {
    const MapPoint corner = SampleBorders.origin;
    final Offset origin = view.toScreen(corner);
    final double side = view.toScreen(corner.moved(east: _metres)).dx - origin.dx;
    return Stack(
      children: <Widget>[
        for (int x = -1; x <= 1; x++)
          for (int y = -1; y <= 1; y++)
            if ((origin & Size.square(side))
                .shift(Offset(x * side, y * side))
                .overlaps(Offset.zero & view.size))
              Positioned(
                left: origin.dx + x * side,
                top: origin.dy + y * side,
                width: side + .5,
                height: side + .5,
                child: Transform.flip(
                  flipX: x.isOdd,
                  flipY: y.isOdd,
                  child: Image.asset(
                    'assets/images/aerial.jpg',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                    gaplessPlayback: true,
                  ),
                ),
              ),
      ],
    );
  }
}

/// A border on the map. Touches go through it to the map.
class BorderShape extends StatelessWidget {
  const BorderShape(this.painter, {super.key});

  final BorderPainter painter;

  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(painter: painter));
}

/// Yellow line, light fill and white corner points.
class BorderPainter extends CustomPainter {
  const BorderPainter({
    required this.corners,
    required this.closed,
    this.line = yellow,
    this.fillOpacity = .16,
    this.dotRadius = 7,
    this.width = 3.5,
  });

  static const Color yellow = Color(0xFFFFD84D);
  static const Color _ink = Color(0xFF14261A);
  static const Color _green = Color(0xFF034B27);

  final List<Offset> corners;
  final bool closed;
  final Color line;
  final double fillOpacity;

  /// Zero draws no points.
  final double dotRadius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (corners.isEmpty) {
      return;
    }
    final Path path = Path()..addPolygon(corners, closed);
    if (corners.length > 2) {
      canvas.drawPath(
        Path()..addPolygon(corners, true),
        Paint()..color = line.withValues(alpha: fillOpacity),
      );
    }
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        path,
        stroke
          ..color = _ink.withValues(alpha: .55)
          ..strokeWidth = width * 2,
      )
      ..drawPath(
        path,
        stroke
          ..color = line
          ..strokeWidth = width,
      );
    if (dotRadius > 0) {
      for (final Offset corner in corners) {
        canvas
          ..drawCircle(corner, dotRadius, Paint()..color = Colors.white)
          ..drawCircle(
            corner,
            dotRadius,
            Paint()
              ..color = _green
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
      }
    }
  }

  @override
  bool shouldRepaint(BorderPainter old) =>
      old.corners != corners ||
      old.closed != closed ||
      old.line != line ||
      old.fillOpacity != fillOpacity;
}

/// A drop shaped pin with the crop inside. Its tip stands on [at].
class CropPin extends StatelessWidget {
  const CropPin({required this.crop, required this.at, super.key, this.size = 52});

  final Crop crop;
  final Offset at;
  final double size;

  @override
  Widget build(BuildContext context) => Positioned(
    left: at.dx - size / 2,
    top: at.dy - size * 1.2,
    width: size,
    height: size * 1.2,
    child: IgnorePointer(
      child: CustomPaint(
        painter: const _PinPainter(),
        child: Align(
          alignment: const Alignment(0, -.42),
          child: AppPicture(crop.picture, size: size * .58, ground: false),
        ),
      ),
    ),
  );
}

class _PinPainter extends CustomPainter {
  const _PinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 50, size.height / 60);
    final Path drop = Path()
      ..moveTo(25, 58)
      ..cubicTo(10, 40, 3, 34, 3, 23)
      ..arcToPoint(const Offset(47, 23), radius: const Radius.circular(22))
      ..cubicTo(47, 34, 40, 40, 25, 58)
      ..close();
    canvas
      ..drawPath(drop, Paint()..color = Colors.white)
      ..drawPath(
        drop,
        Paint()
          ..color = const Color(0xFF034B27)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_PinPainter old) => false;
}
