import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';

class PlacesModule implements FeatureModule {
  const PlacesModule();

  @override
  void register(GetIt locator, DataMode mode) =>
      locator.registerFactory<PlacesCubit>(() => PlacesCubit(locator()));
}
