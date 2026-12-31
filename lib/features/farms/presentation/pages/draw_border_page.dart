import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/border_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/home_on_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/map_sheet.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/place_bar.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Tap the corners of the land, drag them into place, close the line.
class DrawBorderPage extends StatelessWidget {
  const DrawBorderPage({super.key, this.farmId});

  final String? farmId;

  @override
  Widget build(BuildContext context) {
    final Farm? farm = context.read<FarmsCubit>().state.byId(farmId);
    final List<MapPoint> border = farm?.border ?? const <MapPoint>[];
    return BlocProvider<BorderCubit>(
      create: (_) => BorderCubit(border),
      child: _DrawView(
        farm: farm,
        start: border.length > 2
            ? MapView.fit(border, area: const Size(240, 240))
            : homeOnMap(context),
      ),
    );
  }
}

/// Saves the corners of [farm], or hands them back when there is no farm yet.
Future<void> finishBorder(BuildContext context, Farm? farm, List<MapPoint> corners) async {
  if (farm != null) {
    await context.read<FarmsCubit>().saveBorder(farm, corners);
  }
  if (context.mounted) {
    AppToast.success(context, context.tr('Border saved'));
    context.back(corners);
  }
}

class _DrawView extends StatefulWidget {
  const _DrawView({required this.farm, required this.start});

  final Farm? farm;
  final (MapPoint, double) start;

  @override
  State<_DrawView> createState() => _DrawViewState();
}

class _DrawViewState extends State<_DrawView> {
  /// From further away a finger covers more than a whole field.
  static const double _minZoom = 16;

  late final (MapPoint, double) _start = widget.start;
  final GlobalKey<FarmMapState> _map = GlobalKey<FarmMapState>();
  late bool _far = _start.$2 < _minZoom;

  /// Which place the buttons show. Starts at the farmer's home.
  late String _place = _homeCode();

  String _homeCode() {
    final String home = context.read<AccountCubit>().state?.placeCode ?? '';
    return PlaceLevel.commune.codeIn(home) ?? home;
  }

  void _goTo(String code) {
    setState(() => _place = code);
    final List<MapPoint>? area = context.read<PlacesCubit>().state?.areaOf(code);
    if (area != null) {
      _map.currentState!.showAll(area);
    }
  }

  void _onMoved(MapView view) {
    if (_far != view.zoom < _minZoom) {
      setState(() => _far = !_far);
    }
  }

  String _guide(BorderState state) => switch (state) {
    BorderState(closed: false) when _far => 'Find your land. Tap to come closer',
    BorderState(closed: true, canSave: false) => 'The lines cross. Drag the points into order',
    BorderState(closed: true) => 'Is this right? Drag a point to move it',
    BorderState(corners: <MapPoint>[]) => 'Tap the first corner of your land',
    BorderState(canClose: true) => 'Tap the next corner, or finish',
    _ => 'Now tap the next corner',
  };

  @override
  Widget build(BuildContext context) => BlocBuilder<BorderCubit, BorderState>(
    builder: (BuildContext context, BorderState state) {
      final BorderCubit cubit = context.read<BorderCubit>();
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MapGuide(text: context.tr(_guide(state)), onBack: context.back),
            Expanded(
              child: Semantics(
                label: context.tr('Map. Tap to add a corner'),
                child: FarmMap(
                  key: _map,
                  center: _start.$1,
                  zoom: _start.$2,
                  interactive: true,
                  padding: const EdgeInsets.only(bottom: MapSheet.overlap),
                  onMoved: _onMoved,
                  onTap: (MapPoint point, MapView view) => _far
                      ? _map.currentState!.moveTo(point, zoom: view.zoom + 3)
                      : cubit.addCorner(point),
                  overlay: (BuildContext context, MapView view) => <Widget>[
                    BorderShape(
                      BorderPainter(
                        corners: state.corners.map(view.toScreen).toList(),
                        closed: state.closed,
                        fillOpacity: state.closed ? .24 : .12,
                        dotRadius: 0,
                        width: 4,
                      ),
                    ),
                    const MapButtons(),
                    for (final (int i, MapPoint p) in state.corners.indexed)
                      CornerHandle(
                        key: ValueKey<int>(i),
                        number: i + 1,
                        at: view.toScreen(p),
                        onMoved: (Offset by) =>
                            cubit.moveCorner(i, view.toGround(view.toScreen(p) + by)),
                      ),
                  ],
                ),
              ),
            ),
            MapSheet(
              // Both parts take the same room, so the map stays still under
              // the finger when the first corner is marked.
              child: IndexedStack(
                index: state.corners.isEmpty ? 0 : 1,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      Text(context.tr('Where is your land?'), style: context.text.titleLarge),
                      PlaceBar(code: _place, onChanged: _goTo),
                    ],
                  ),
                  Column(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      MeasureLine(
                        value: state.hectares.toStringAsFixed(2),
                        unit: context.tr('hectares'),
                        corners: state.corners.length,
                      ),
                      Row(
                        spacing: AppSpacing.sm,
                        children: <Widget>[
                          Expanded(
                            child: AppButton.secondary(
                              label: context.tr('Undo'),
                              icon: AppIcons.undo,
                              expand: true,
                              onPressed: cubit.undo,
                            ),
                          ),
                          Expanded(
                            child: AppButton.secondary(
                              label: context.tr('Start again'),
                              expand: true,
                              onPressed: cubit.startAgain,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PageFooter(
              children: <Widget>[
                if (state.closed)
                  AppButton(
                    label: context.tr('Save this border'),
                    icon: AppIcons.check,
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: state.canSave
                        ? () => finishBorder(context, widget.farm, state.corners)
                        : null,
                  )
                else
                  AppButton(
                    label: context.tr('Close the border'),
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: state.canClose ? cubit.join : null,
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// A numbered point to drag. The touch area is bigger than the picture.
class CornerHandle extends StatefulWidget {
  const CornerHandle({required this.number, required this.at, required this.onMoved, super.key});

  final int number;
  final Offset at;
  final ValueChanged<Offset> onMoved;

  @override
  State<CornerHandle> createState() => _CornerHandleState();
}

class _CornerHandleState extends State<CornerHandle> {
  bool _held = false;

  @override
  Widget build(BuildContext context) => Positioned(
    left: widget.at.dx - 24,
    top: widget.at.dy - 24,
    child: Semantics(
      label: context.tr('Corner {n}', <String, Object>{'n': widget.number}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onPanDown: (_) => setState(() => _held = true),
        onPanUpdate: (DragUpdateDetails d) => widget.onMoved(d.delta),
        onPanEnd: (_) => setState(() => _held = false),
        onPanCancel: () => setState(() => _held = false),
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              width: _held ? 38 : 28,
              height: _held ? 38 : 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppLook.light.palette.primary, width: 3),
              ),
              child: ExcludeSemantics(
                child: Text(
                  '${widget.number}',
                  textScaler: TextScaler.noScaling,
                  style: context.text.labelSmall!.copyWith(
                    color: AppLook.light.palette.primary,
                    fontWeight: AppFontWeight.semibold,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The live size, big, with the number of corners.
class MeasureLine extends StatelessWidget {
  const MeasureLine({required this.value, required this.unit, required this.corners, super.key});

  final String value;
  final String unit;
  final int corners;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: <Widget>[
      Expanded(
        child: Text.rich(
          TextSpan(
            text: value,
            style: context.text.displaySmall,
            children: <InlineSpan>[TextSpan(text: '  $unit', style: context.text.bodyLarge)],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          context.tr('{n} corners', <String, Object>{'n': corners}),
          style: context.text.bodyMedium,
        ),
      ),
    ],
  );
}
