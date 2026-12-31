import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/mock_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/saved_sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';

class FarmsModule implements FeatureModule {
  const FarmsModule({this.keepFarms = false});

  /// Keeps farms on the phone in [DataMode.mock] too.
  final bool keepFarms;

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<FarmsRepository>(
        () => switch (mode) {
          DataMode.mock when keepFarms => SavedSampleFarms(
            LocalFarmsRepository(locator<AppDatabase>().farmsDao),
            locator<AppDatabase>().settingsDao,
          ),
          DataMode.mock => MockFarmsRepository(),
          DataMode.local => LocalFarmsRepository(locator<AppDatabase>().farmsDao),
        },
      )
      ..registerFactory<FarmsCubit>(() => FarmsCubit(locator()));
  }
}
