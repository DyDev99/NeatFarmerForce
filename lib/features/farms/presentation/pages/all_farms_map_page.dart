import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/farms_tab.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/home_on_map.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class AllFarmsMapPage extends StatelessWidget {
  const AllFarmsMapPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<FarmsCubit, FarmsState>(
    builder: (BuildContext context, FarmsState state) {
      final List<Farm> marked = state.farms.where((Farm f) => f.hasBorder).toList();
      final (MapPoint center, double zoom) = marked.isEmpty
          ? homeOnMap(context)
          : MapView.fit(
              <MapPoint>[for (final Farm f in marked) ...f.border],
              area: const Size(280, 280),
              maxZoom: 18,
            );
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PageTitle(
              title: context.tr('Your farms'),
              subtitle: farmsSummary(context, state),
              onBack: context.back,
            ),
            Expanded(
              child: FarmMap(
                center: center,
                zoom: zoom,
                interactive: true,
                overlay: (BuildContext context, MapView view) => <Widget>[
                  for (final Farm farm in marked)
                    BorderShape(
                      BorderPainter(
                        corners: farm.border.map(view.toScreen).toList(),
                        closed: true,
                        line: farm.status.isGood
                            ? const Color(0xFFD8F59A)
                            : const Color(0xFFFFB347),
                        fillOpacity: .2,
                        dotRadius: 0,
                      ),
                    ),
                  for (final Farm farm in marked) ..._label(context, view, farm),
                  const MapButtons(),
                ],
              ),
            ),
            PageFooter(
              children: <Widget>[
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
    },
  );

  List<Widget> _label(BuildContext context, MapView view, Farm farm) {
    const double width = 134;
    final Offset middle = view.toScreen(centerOf(farm.border));
    final double left = middle.dx - width / 2;
    return <Widget>[
      CropPin(crop: farm.crop, at: middle + const Offset(0, 4), size: 48),
      Positioned(
        left: left,
        top: middle.dy + 8,
        width: width,
        child: Material(
          color: context.scheme.surface,
          borderRadius: context.shape.small,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.open(AppRoute.farm, arguments: farm.id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSpacing.touch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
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
                      context.tr(farm.status.label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall!.copyWith(color: context.tone(farm.tone).solid),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}
