import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart' as tiles;
import 'package:latlong2/latlong.dart' as tiles;

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/app_keys.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';

/// Photos of the land from above, by Esri. Moves and zooms like Google Maps.
class SatelliteMap extends StatefulWidget {
  const SatelliteMap({
    required this.center,
    required this.zoom,
    required this.onMoved,
    required this.onTap,
    super.key,
    this.padding = EdgeInsets.zero,
    this.interactive = false,
  });

  /// Where it opens. Later [SatelliteMapState.glideTo] moves it.
  final MapPoint center;
  final double zoom;

  /// Covered edges. The center lies in the middle of what is left.
  final EdgeInsets padding;
  final bool interactive;
  final void Function(MapPoint center, double zoom) onMoved;
  final ValueChanged<MapPoint> onTap;

  @override
  State<SatelliteMap> createState() => SatelliteMapState();
}

class SatelliteMapState extends State<SatelliteMap> with SingleTickerProviderStateMixin {
  /// Esri has photos of all Cambodia up to this zoom. Closer ones are enlarged.
  static const int _sharpest = 18;
  static const double _closest = 20;

  static const String _open =
      'https://services.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  static const String _withKey =
      'https://ibasemaps-api.arcgis.com/arcgis/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}?token={key}';

  /// Read once for all maps.
  static Future<String>? _key;

  final tiles.MapController _map = tiles.MapController();
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..addListener(_step);
  bool _ready = false;
  (MapPoint, double) _from = (const MapPoint(0, 0), 0);
  late (MapPoint, double) _to = (widget.center, widget.zoom);

  static Future<String> _readKey() async {
    try {
      return await AppKeys.satellite();
    } on MissingPluginException {
      return '';
    }
  }

  @override
  void dispose() {
    _glide.dispose();
    _map.dispose();
    super.dispose();
  }

  void glideTo(MapPoint center, double zoom) {
    _to = (center, zoom.clamp(3, _closest));
    if (!_ready) {
      return;
    }
    final tiles.MapCamera now = _map.camera;
    _from = (MapPoint(now.center.latitude, now.center.longitude), now.zoom);
    _glide.forward(from: 0);
  }

  void _step() {
    final double t = Curves.easeInOut.transform(_glide.value);
    double between(double a, double b) => a + (b - a) * t;
    _map.move(
      tiles.LatLng(
        between(_from.$1.latitude, _to.$1.latitude),
        between(_from.$1.longitude, _to.$1.longitude),
      ),
      between(_from.$2, _to.$2),
    );
  }

  void _moved(tiles.MapCamera camera, bool byFinger) {
    if (byFinger) {
      _glide.stop();
    }
    void tell() {
      if (mounted) {
        widget.onMoved(MapPoint(camera.center.latitude, camera.center.longitude), camera.zoom);
      }
    }

    // A new size is told in the middle of building the page.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => tell());
    } else {
      tell();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      // The map reaches past the page on one side, so that its own middle is
      // the middle of the free part.
      final Offset middle = widget.padding.deflateRect(Offset.zero & box.biggest).center;
      final double halfWidth = math.max(middle.dx, box.maxWidth - middle.dx);
      final double halfHeight = math.max(middle.dy, box.maxHeight - middle.dy);
      return Stack(
        children: <Widget>[
          Positioned(
            left: middle.dx - halfWidth,
            top: middle.dy - halfHeight,
            width: halfWidth * 2,
            height: halfHeight * 2,
            child: IgnorePointer(ignoring: !widget.interactive, child: _tiles()),
          ),
          Positioned(
            left: widget.padding.left + 6,
            right: widget.padding.right + 6,
            bottom: widget.padding.bottom + 4,
            child: const IgnorePointer(child: _Credit()),
          ),
        ],
      );
    },
  );

  Widget _tiles() => FutureBuilder<String>(
    future: _key ??= _readKey(),
    builder: (BuildContext context, AsyncSnapshot<String> key) => tiles.FlutterMap(
      mapController: _map,
      options: tiles.MapOptions(
        initialCenter: tiles.LatLng(widget.center.latitude, widget.center.longitude),
        initialZoom: widget.zoom,
        minZoom: 3,
        maxZoom: _closest,
        backgroundColor: const Color(0xFF3B4A3A),
        interactionOptions: const tiles.InteractionOptions(
          // The border is drawn for a map with north on top.
          flags:
              tiles.InteractiveFlag.drag |
              tiles.InteractiveFlag.flingAnimation |
              tiles.InteractiveFlag.pinchMove |
              tiles.InteractiveFlag.pinchZoom,
        ),
        onMapReady: () {
          _ready = true;
          _map.move(tiles.LatLng(_to.$1.latitude, _to.$1.longitude), _to.$2);
        },
        onPositionChanged: _moved,
        onTap: (_, tiles.LatLng p) => widget.onTap(MapPoint(p.latitude, p.longitude)),
      ),
      children: <Widget>[
        if (key.data case final String k)
          tiles.TileLayer(
            urlTemplate: k.isEmpty ? _open : _withKey,
            additionalOptions: <String, String>{'key': k},
            maxNativeZoom: _sharpest,
            userAgentPackageName: 'com.neatfarmerforce.nff',
            // Pictures that were seen before also show without internet. A
            // missing one is no error, and its address holds the key.
            tileProvider: tiles.NetworkTileProvider(
              silenceExceptions: true,
              cachingProvider: tiles.BuiltInMapCachingProvider.getOrCreateInstance(
                maxCacheSize: 150000000,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Esri asks for its name and its sources on every map.
class _Credit extends StatelessWidget {
  const _Credit();

  @override
  Widget build(BuildContext context) => const Text(
    'Powered by Esri | Esri, Vantor, Earthstar Geographics, and the GIS User Community',
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    textScaler: TextScaler.noScaling,
    style: TextStyle(
      fontSize: 9,
      height: 1.2,
      color: Colors.white,
      shadows: <Shadow>[Shadow(blurRadius: 3), Shadow(blurRadius: 3)],
    ),
  );
}
