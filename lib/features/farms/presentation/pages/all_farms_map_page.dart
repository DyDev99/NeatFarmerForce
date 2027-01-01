import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/farms_tab.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/field_colors.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/home_on_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/map_info.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/place_lines_layer.dart';
import 'package:nff_farmer_app/features/places/presentation/place_lines_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// All farms: a colored area for each field, and only a pin for a farm whose
/// border is not drawn yet.
class AllFarmsMapPage extends StatefulWidget {
  const AllFarmsMapPage({super.key});

  @override
  State<AllFarmsMapPage> createState() => _AllFarmsMapPageState();
}

class _AllFarmsMapPageState extends State<AllFarmsMapPage> {
  final GlobalKey<FarmMapState> _map = GlobalKey<FarmMapState>();

  static List<MapPoint> _pointsOf(List<Farm> farms) => <MapPoint>[
    for (final Farm f in farms)
      if (f.hasBorder) ...f.border else ?f.position,
  ];

  /// The buttons lie on the top of the map. The farms come below them.
  static const double _buttonRow = 64;
  static const EdgeInsets _free = EdgeInsets.only(top: _buttonRow);

  List<MapPoint>? _seen;
  late (MapPoint, double) _start;

  /// Where the map opens. Changes only when the farms do: a legend that grows
  /// must not take the map away from where the farmer moved it.
  (MapPoint, double) _look(BuildContext context, List<Farm> shown, Size size) {
    final List<MapPoint> points = _pointsOf(shown);
    if (!listEquals(points, _seen)) {
      _seen = points;
      _start = points.isEmpty
          ? homeOnMap(context)
          // Room for the names around the fields.
          : MapView.fit(
              points,
              area: Size(
                math.max(120, size.width - 150),
                math.max(90, size.height - _buttonRow - 150),
              ),
              maxZoom: _closest(shown),
            );
    }
    return _start;
  }

  /// A pin alone says little about the land, so the map stays further away.
  static double _closest(List<Farm> farms) => farms.any((Farm f) => f.hasBorder) ? 18 : 15;

  void _open(Farm farm) => unawaited(context.open(AppRoute.farm, arguments: farm.id));

  /// A tap on a field or a pin opens the farm.
  void _tapped(List<Farm> farms, MapPoint point, MapView view) {
    final Offset finger = view.toScreen(point);
    for (final Farm f in farms.reversed) {
      final Offset pin = view.toScreen(f.place!) - const Offset(0, 14);
      if ((finger - pin).distance < 26 || (f.hasBorder && isInside(point, f.border))) {
        return _open(f);
      }
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider<PlaceLinesCubit>(
    create: (_) => PlaceLinesCubit(locator()),
    child: BlocBuilder<FarmsCubit, FarmsState>(builder: _page),
  );

  Widget _page(BuildContext context, FarmsState state) {
    final PlaceLinesState lines = context.watch<PlaceLinesCubit>().state;
    final List<Farm> shown = state.farms.where((Farm f) => f.place != null).toList();
    final Farm? missing = state.farms.where((Farm f) => f.place == null).firstOrNull;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PageTitle(
            title: context.tr('Your farms'),
            subtitle: farmsSummary(context, state),
            onBack: context.back,
            trailing: AppIconButton(
              icon: AppIcons.info,
              label: context.tr('About this map'),
              onPressed: () => showMapInfo(context),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                final (MapPoint center, double zoom) = _look(context, shown, box.biggest);
                return FarmMap(
                  key: _map,
                  center: center,
                  zoom: zoom,
                  interactive: true,
                  padding: _free,
                  onTap: (MapPoint p, MapView view) => _tapped(shown, p, view),
                  overlay: (BuildContext context, MapView view) => <Widget>[
                    if (lines.shown && lines.lines != null)
                      PlaceLinesLayer(lines: lines.lines!, view: view),
                    for (final Farm farm in shown)
                      if (farm.hasBorder)
                        BorderShape(
                          BorderPainter(
                            corners: farm.border.map(view.toScreen).toList(),
                            closed: true,
                            line: FieldColors.of(farm, state.farms),
                            fillOpacity: .32,
                            dotRadius: 0,
                          ),
                        ),
                    ..._labels(context, view, shown),
                    Positioned(
                      left: 12,
                      top: 12,
                      right: 92,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          if (shown.isNotEmpty)
                            PillButton(
                              icon: AppIcons.place,
                              label: context.tr('All my farms'),
                              onPressed: () => _map.currentState?.showAll(
                                _pointsOf(shown),
                                maxZoom: _closest(shown),
                              ),
                            ),
                          Semantics(
                            toggled: lines.shown,
                            child: PillButton(
                              icon: lines.shown ? AppIcons.check : AppIcons.map,
                              label: context.tr('District lines'),
                              onPressed: context.read<PlaceLinesCubit>().toggle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const MapButtons(top: 12),
                  ],
                );
              },
            ),
          ),
          MapLegend(
            signs: <MapSign>[
              MapSign.field,
              if (shown.any((Farm f) => !f.hasBorder)) MapSign.place,
              if (lines.shown) MapSign.lines,
            ],
          ),
          PageFooter(
            children: <Widget>[
              if (missing != null)
                AppButton.outlined(
                  label: context.tr('Put {farm} on the map', <String, Object>{
                    'farm': missing.title(context),
                  }),
                  icon: AppIcons.place,
                  expand: true,
                  onPressed: () => context.open(AppRoute.borderWay, arguments: missing.id),
                ),
              AppButton(
                label: context.tr('Add a farm'),
                icon: AppIcons.add,
                size: AppButtonSize.large,
                expand: true,
                onPressed: () => context.open(AppRoute.land),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// A pin for each farm, and a card with its name under or over the field,
  /// where it covers neither a field nor a button. Coming closer makes room.
  List<Widget> _labels(BuildContext context, MapView view, List<Farm> farms) {
    final double scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final Size card = Size(144, 54 * scale);
    final Rect screen = Offset.zero & view.size;
    final Map<Farm, Offset> places = <Farm, Offset>{
      for (final Farm f in farms) f: view.toScreen(f.place!) + const Offset(0, 14),
    };
    // Each field with its pin.
    final Map<Farm, Rect> fields = <Farm, Rect>{
      for (final MapEntry<Farm, Offset>(key: Farm f, value: Offset at) in places.entries)
        f: f.border
            .map(view.toScreen)
            .fold(
              Rect.fromLTRB(at.dx - 20, at.dy - 48, at.dx + 20, at.dy),
              (Rect r, Offset o) => r.expandToInclude(Rect.fromCircle(center: o, radius: 2)),
            ),
    };
    final List<Rect> taken = <Rect>[
      Rect.fromLTWH(0, 0, view.size.width - 92, _buttonRow),
      Rect.fromLTWH(view.size.width - 80, 0, 80, 200),
    ];
    final List<Widget> cards = <Widget>[];
    for (final MapEntry<Farm, Rect>(key: Farm farm, value: Rect field) in fields.entries) {
      if (!field.overlaps(screen)) {
        continue;
      }
      double within(double left) =>
          left.clamp(4, math.max(4, view.size.width - card.width - 4)).toDouble();
      final List<Offset> corners = <Offset>[
        for (final double top in <double>[field.bottom + 4, field.top - card.height - 4])
          for (final double left in <double>[
            field.center.dx - card.width / 2,
            field.right - card.width,
            field.left,
            // Just beside the buttons on the right.
            math.min(field.left, view.size.width - 84 - card.width),
          ])
            Offset(within(left), top),
      ];
      for (final Offset corner in corners) {
        final Rect place = corner & card;
        if (place.overlaps(screen) &&
            !taken.any(place.overlaps) &&
            !fields.values.any(place.overlaps)) {
          taken.add(place);
          cards.add(Positioned.fromRect(rect: place, child: _card(context, farm)));
          break;
        }
      }
    }
    return <Widget>[
      for (final MapEntry<Farm, Offset>(key: Farm farm, value: Offset at) in places.entries)
        if (fields[farm]!.overlaps(screen)) CropPin(crop: farm.crop, at: at, size: 40),
      ...cards,
    ];
  }

  Widget _card(BuildContext context, Farm farm) {
    final FarmCare care = context.careOf(farm);
    return Material(
      color: context.scheme.surface,
      borderRadius: context.shape.small,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(farm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                farm.title(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                context.tr(farm.hasBorder ? care.status : 'No border yet'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall!.copyWith(
                  color: farm.hasBorder ? context.tone(care.tone).solid : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
