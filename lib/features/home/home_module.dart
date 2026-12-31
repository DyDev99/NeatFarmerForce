import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/home/data/local/local_jobs_repository.dart';
import 'package:nff_farmer_app/features/home/data/mock_jobs_repository.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';
import 'package:nff_farmer_app/features/home/presentation/cubit/jobs_cubit.dart';

class HomeModule implements FeatureModule {
  const HomeModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<JobsRepository>(
        () => switch (mode) {
          DataMode.mock => MockJobsRepository(),
          DataMode.local => LocalJobsRepository(locator<AppDatabase>().jobsDao),
        },
      )
      ..registerFactory<JobsCubit>(() => JobsCubit(locator()));
  }
}
