import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/farms/data/mock_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/remove_sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';

class FarmsModule implements FeatureModule {
  const FarmsModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<FarmsRepository>(
        () => switch (mode) {
          DataMode.mock => MockFarmsRepository(),
          DataMode.local => FarmsWithoutSamples(
            locator<AppDatabase>().farmsDao,
            locator<AppDatabase>().settingsDao,
          ),
        },
      )
      ..registerFactory<FarmsCubit>(() => FarmsCubit(locator()));
  }
}
