import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';

/// Where a map opens when there is no border yet: near the farmer's home, or
/// over the whole country when that is not known.
(MapPoint center, double zoom) homeOnMap(BuildContext context) {
  if (locator<MapSource>() == MapSource.picture) {
    return (centerOf(SampleBorders.rice), 18.5);
  }
  final List<MapPoint>? home = context.read<PlacesCubit>().state?.areaOf(
    context.read<AccountCubit>().state?.placeCode ?? '',
  );
  return home == null
      ? (const MapPoint(12.6, 104.9), 7)
      : MapView.fit(home, area: const Size(340, 340));
}
