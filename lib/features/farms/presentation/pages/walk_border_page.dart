import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/walk_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/border_way_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/draw_border_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/home_on_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/map_sheet.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Carry the phone around the land and mark each corner on the way.
class WalkBorderPage extends StatelessWidget {
  const WalkBorderPage({super.key, this.farmId});

  final String? farmId;

  @override
  Widget build(BuildContext context) => BlocProvider<WalkCubit>(
    create: (_) => WalkCubit(locator())..start(),
    child: _WalkView(farm: context.read<FarmsCubit>().state.byId(farmId)),
  );
}

class _WalkView extends StatelessWidget {
  const _WalkView({required this.farm});

  final Farm? farm;

  static String _guide(WalkState s) => switch (s) {
    WalkState(isFinished: true, canSave: false) => 'The lines cross. Go back and mark again',
    WalkState(isFinished: true) => 'You walked all the way round',
    WalkState(here: null) => 'Looking for your place',
    WalkState(corners: <MapPoint>[]) => 'Stand on the first corner',
    _ => 'Walk to the next corner',
  };

  static (MapPoint, double) _look(BuildContext context, WalkState s) {
    if (s.isFinished) {
      return MapView.fit(s.corners, area: const Size(240, 240));
    }
    return s.here == null ? homeOnMap(context) : (s.here!.point, 18.5);
  }

  String _note(BuildContext context, WalkState s) {
    if (s.problem != null) {
      return context.tr(s.problem!.message);
    }
    if (s.isFinished) {
      return context.tr('Check that the yellow line follows your land.');
    }
    if (s.here == null) {
      return context.tr('Stay outside, under the open sky.');
    }
    return context.tr('Your place is right to about {n} m.', <String, Object>{
      'n': s.here!.accuracy.ceil(),
    });
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<WalkCubit, WalkState>(
    builder: (BuildContext context, WalkState state) {
      final WalkCubit cubit = context.read<WalkCubit>();
      final (MapPoint center, double zoom) = _look(context, state);
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MapGuide(text: context.tr(_guide(state)), onBack: context.back),
            Expanded(
              child: FarmMap(
                center: center,
                zoom: zoom,
                interactive: true,
                padding: const EdgeInsets.only(bottom: MapSheet.overlap),
                overlay: (BuildContext context, MapView view) => _overlay(view, state),
              ),
            ),
            MapSheet(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: <Widget>[
                  MeasureLine(
                    value: state.isFinished
                        ? state.hectares.toStringAsFixed(2)
                        : '${state.walked.round()}',
                    unit: context.tr(state.isFinished ? 'hectares' : 'm walked'),
                    corners: state.corners.length,
                  ),
                  NoteBox(quiet: state.problem == null, text: _note(context, state)),
                  if (state.corners.isNotEmpty)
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
                        if (!state.isFinished)
                          Expanded(
                            child: AppButton.secondary(
                              label: context.tr('Finish'),
                              expand: true,
                              onPressed: state.canFinish ? cubit.finish : null,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            PageFooter(
              children: <Widget>[
                if (state.isFinished)
                  AppButton(
                    label: context.tr('Save this border'),
                    icon: AppIcons.check,
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: state.canSave
                        ? () => finishBorder(context, farm, state.corners)
                        : null,
                  )
                else if (state.problem != null)
                  AppButton(
                    label: context.tr('Try again'),
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: cubit.start,
                  )
                else
                  AppButton(
                    label: context.tr('Mark this corner'),
                    size: AppButtonSize.large,
                    expand: true,
                    onPressed: state.canMark ? cubit.markCorner : null,
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );

  static List<Widget> _overlay(MapView view, WalkState state) {
    final List<Offset> marked = state.corners.map(view.toScreen).toList();
    final Offset? here = state.here == null || state.isFinished
        ? null
        : view.toScreen(state.here!.point);
    return <Widget>[
      BorderShape(
        BorderPainter(
          corners: <Offset>[...marked, ?here],
          closed: state.isFinished,
          fillOpacity: state.isFinished ? .24 : 0,
          dotRadius: 9,
          width: 4,
        ),
      ),
      if (here != null)
        Positioned(
          left: here.dx - 26,
          top: here.dy - 26,
          child: const IgnorePointer(child: WalkerDot()),
        ),
    ];
  }
}
