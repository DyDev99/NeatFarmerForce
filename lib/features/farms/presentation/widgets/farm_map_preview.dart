import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/field_colors.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/home_on_map.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The map at the top of a farm page: border, corner points and a pin.
class FarmMapPreview extends StatelessWidget {
  const FarmMapPreview({required this.farm, super.key});

  final Farm farm;

  @override
  Widget build(BuildContext context) {
    final (MapPoint middle, double zoom) = farm.hasBorder
        ? MapView.fit(farm.border, area: const Size(105, 105), maxZoom: 18)
        : farm.place == null
        ? homeOnMap(context)
        : (farm.place!, 14);
    final double top = MediaQuery.paddingOf(context).top;
    return HeroPanel(
      height: 184 + top,
      corner: 72,
      child: Semantics(
        label: context.tr(
          farm.hasBorder ? '{farm} from above, with its border' : '{farm} from above',
          <String, Object>{'farm': farm.title(context)},
        ),
        child: FarmMap(
          center: middle,
          zoom: zoom,
          // The buttons on the left cover neither the farm nor Google's name.
          padding: EdgeInsets.only(left: 222, top: top),
          overlay: (BuildContext context, MapView view) => <Widget>[
            if (farm.hasBorder) ...<Widget>[
              BorderShape(
                BorderPainter(
                  corners: farm.border.map(view.toScreen).toList(),
                  closed: true,
                  line: FieldColors.of(farm, context.read<FarmsCubit>().state.farms),
                ),
              ),
            ],
            if (farm.place != null)
              CropPin(crop: farm.crop, at: view.toScreen(middle) + const Offset(0, 14), size: 46),
            Positioned(
              left: 16,
              top: top + 12,
              child: RoundIconButton(
                icon: AppIcons.back,
                label: context.tr('Back'),
                onPressed: context.back,
              ),
            ),
            Positioned(
              left: 16,
              bottom: 14,
              child: PillButton(
                icon: AppIcons.map,
                label: context.tr(farm.hasBorder ? 'Map and border' : 'Mark the border'),
                onPressed: () => context.open(
                  farm.hasBorder ? AppRoute.farmMap : AppRoute.borderWay,
                  arguments: farm.id,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
