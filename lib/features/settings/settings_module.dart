import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/settings/data/local/local_settings_repository.dart';
import 'package:nff_farmer_app/features/settings/data/mock_settings_repository.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';

class SettingsModule implements FeatureModule {
  const SettingsModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<SettingsRepository>(
        () => switch (mode) {
          DataMode.mock => MockSettingsRepository(),
          DataMode.local => LocalSettingsRepository(locator<AppDatabase>().settingsDao),
        },
      )
      ..registerFactory<SettingsCubit>(() => SettingsCubit(locator()));
  }
}
