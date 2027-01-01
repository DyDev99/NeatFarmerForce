import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/border_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/field_colors.dart';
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
            : farm?.place == null
            ? homeOnMap(context)
            // A district is only about right: the farmer comes closer alone.
            : (farm!.place!, 15),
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
    BorderState(closed: true) => 'Is this right? Drag a point, or tap + for a new one',
    BorderState(corners: <MapPoint>[]) => 'Tap the first corner of your land',
    BorderState(canClose: true) => 'Tap the next corner, or finish',
    _ => 'Now tap the next corner',
  };

  /// The farmer's other fields, thin and with their names, so that nobody draws
  /// the same land twice.
  List<Widget> _otherFields(BuildContext context, MapView view) {
    final List<Farm> farms = context.watch<FarmsCubit>().state.farms;
    final Rect screen = Offset.zero & view.size;
    return <Widget>[
      for (final Farm f in farms)
        if (f.hasBorder && f.id != widget.farm?.id)
          if (f.border.map(view.toScreen).toList() case final List<Offset> corners
              when (Path()..addPolygon(corners, true)).getBounds().overlaps(screen)) ...<Widget>[
            BorderShape(
              BorderPainter(
                corners: corners,
                closed: true,
                line: FieldColors.of(f, farms),
                dotRadius: 0,
                width: 1.5,
              ),
            ),
            FieldName(name: f.title(context), at: view.toScreen(centerOf(f.border))),
          ],
    ];
  }

  /// A plus in the middle of a side, when the side is long enough for it.
  static Widget? _between(BorderCubit cubit, MapView view, int i, MapPoint p, MapPoint next) {
    final Offset a = view.toScreen(p);
    final Offset b = view.toScreen(next);
    return (b - a).distance < 110
        ? null
        : NewCornerHandle(
            at: (a + b) / 2,
            onTap: () => cubit.insertAfter(i, view.toGround((a + b) / 2)),
          );
  }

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
                    ..._otherFields(context, view),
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
                    if (state.closed && state.corners.length < BorderCubit.maxCorners)
                      for (final (int i, MapPoint p) in state.corners.indexed)
                        ?_between(cubit, view, i, p, state.corners[(i + 1) % state.corners.length]),
                    for (final (int i, MapPoint p) in state.corners.indexed)
                      CornerHandle(
                        key: ValueKey<int>(i),
                        number: i + 1,
                        at: view.toScreen(p),
                        onStart: cubit.startMove,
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
  const CornerHandle({
    required this.number,
    required this.at,
    required this.onMoved,
    super.key,
    this.onStart,
  });

  final int number;
  final Offset at;
  final VoidCallback? onStart;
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
        onPanStart: (_) => widget.onStart?.call(),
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

/// A small plus between two corners. A tap makes a corner there.
class NewCornerHandle extends StatelessWidget {
  const NewCornerHandle({required this.at, required this.onTap, super.key});

  final Offset at;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Positioned(
    left: at.dx - 24,
    top: at.dy - 24,
    child: Semantics(
      button: true,
      label: context.tr('New corner'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppLook.light.palette.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(AppIcons.add, size: 16, color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The name of a field that is there already.
class FieldName extends StatelessWidget {
  const FieldName({required this.name, required this.at, super.key});

  final String name;
  final Offset at;

  @override
  Widget build(BuildContext context) => Positioned(
    left: at.dx - 60,
    top: at.dy - 12,
    width: 120,
    child: IgnorePointer(
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        style: context.text.titleSmall!.copyWith(
          color: Colors.white,
          shadows: const <Shadow>[Shadow(blurRadius: 4), Shadow(blurRadius: 4)],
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
