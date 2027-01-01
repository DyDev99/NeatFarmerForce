import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/records/data/local/local_records_repository.dart';
import 'package:nff_farmer_app/features/records/data/mock_records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/record_form_cubit.dart';

class RecordsModule implements FeatureModule {
  const RecordsModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<RecordsRepository>(
        () => switch (mode) {
          DataMode.mock => MockRecordsRepository(),
          DataMode.local => LocalRecordsRepository(locator<AppDatabase>().recordsDao),
        },
      )
      ..registerFactory<DiaryCubit>(() => DiaryCubit(locator()))
      ..registerFactoryParam<RecordFormCubit, WorkKind, String?>(
        (WorkKind kind, String? farmId) =>
            RecordFormCubit(locator(), locator(), locator(), kind: kind, farmId: farmId),
      );
  }
}
