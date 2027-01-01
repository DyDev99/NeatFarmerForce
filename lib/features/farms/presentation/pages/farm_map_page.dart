import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/field_colors.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/map_info.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/map_sheet.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The border of one farm with the length of each side.
class FarmMapPage extends StatelessWidget {
  const FarmMapPage({required this.farmId, super.key});

  final String farmId;

  @override
  Widget build(BuildContext context) {
    final Farm? farm = context.select((FarmsCubit c) => c.state.byId(farmId));
    if (farm == null || !farm.hasBorder) {
      return AppPage(
        title: context.tr('Map'),
        children: <Widget>[
          AppEmptyState(
            icon: AppIcons.map,
            title: context.tr('No border yet'),
            message: context.tr('Mark the corners once. Then the app knows the size.'),
            actionLabel: context.tr('Mark the border'),
            onAction: () => context.open(AppRoute.borderWay, arguments: farmId),
          ),
        ],
      );
    }
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: _BorderMap(farm: farm)),
          MapSheet(child: _Facts(farm: farm)),
          PageFooter(
            children: <Widget>[
              AppButton(
                label: context.tr('Change the border'),
                icon: AppIcons.edit,
                size: AppButtonSize.large,
                expand: true,
                onPressed: () => context.open(AppRoute.borderWay, arguments: farm.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BorderMap extends StatelessWidget {
  const _BorderMap({required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.paddingOf(context).top;
    final List<double> sides = sideLengths(farm.border);
    final MapPoint middle = centerOf(farm.border);
    final (MapPoint center, double zoom) = MapView.fit(farm.border, area: const Size(240, 240));
    return FarmMap(
      center: center,
      zoom: zoom,
      interactive: true,
      padding: EdgeInsets.only(top: top, bottom: MapSheet.overlap),
      overlay: (BuildContext context, MapView view) {
        final List<Offset> corners = farm.border.map(view.toScreen).toList();
        return <Widget>[
          BorderShape(
            BorderPainter(
              corners: corners,
              closed: true,
              line: FieldColors.of(farm, context.read<FarmsCubit>().state.farms),
              fillOpacity: .24,
              dotRadius: 9,
            ),
          ),
          CropPin(crop: farm.crop, at: view.toScreen(middle) + const Offset(0, 24), size: 58),
          for (final (int i, double length) in sides.indexed)
            _SideLabel(
              at: (corners[i] + corners[(i + 1) % corners.length]) / 2,
              text: '${length.round()} m',
            ),
          Positioned(
            left: 16,
            top: top + 16,
            child: Row(
              spacing: AppSpacing.xs,
              children: <Widget>[
                RoundIconButton(
                  icon: AppIcons.back,
                  label: context.tr('Back'),
                  onPressed: context.back,
                ),
                const MapInfoButton(),
              ],
            ),
          ),
          MapButtons(top: top + 16),
        ];
      },
    );
  }
}

class _SideLabel extends StatelessWidget {
  const _SideLabel({required this.at, required this.text});

  final Offset at;
  final String text;

  @override
  Widget build(BuildContext context) => Positioned(
    left: at.dx - 34,
    top: at.dy - 15,
    width: 68,
    height: 30,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppLook.light.palette.text,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: context.text.titleSmall!.copyWith(color: Colors.white, height: 1),
          ),
        ),
      ),
    ),
  );
}

class _Facts extends StatelessWidget {
  const _Facts({required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context) {
    final double around = sideLengths(farm.border).fold<double>(0, (double a, double b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(farm.title(context), style: context.text.headlineMedium),
        Text(
          <String>[context.tr(farm.crop.label), context.tr(farm.land.label)].join(', '),
          style: context.text.bodyMedium,
        ),
        const Gap.sm(),
        const Divider(),
        const Gap.xs(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _Fact(value: AppFormat.hectares(farm.hectares), label: context.tr('hectares')),
            _Fact(value: '${around.round()} m', label: context.tr('all the way round')),
            _Fact(value: '${farm.border.length}', label: context.tr('corners')),
          ],
        ),
        const Gap.xs(),
        Text(
          context.tr('For your farm work. Not an official map.'),
          style: context.text.bodyMedium,
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(value, style: context.text.titleLarge!.copyWith(color: context.scheme.onSurface)),
        Text(label, style: context.text.bodyMedium),
      ],
    ),
  );
}
