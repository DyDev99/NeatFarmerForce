import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/money/data/mock_seasons_repository.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/money/presentation/cubit/last_season_cubit.dart';

class MoneyModule implements FeatureModule {
  const MoneyModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<SeasonsRepository>(
        () => switch (mode) {
          DataMode.mock => const MockSeasonsRepository(),
          DataMode.local => const EmptySeasonsRepository(),
        },
      )
      ..registerFactory<LastSeasonCubit>(() => LastSeasonCubit(locator()));
  }
}
