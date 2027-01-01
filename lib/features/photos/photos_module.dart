import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/photos/data/local_photos_repository.dart';
import 'package:nff_farmer_app/features/photos/data/mock_photos.dart';
import 'package:nff_farmer_app/features/photos/data/phone_camera.dart';
import 'package:nff_farmer_app/features/photos/data/photo_files.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/photos/presentation/cubit/photos_cubit.dart';

class PhotosModule implements FeatureModule {
  const PhotosModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<PhotoFiles>(PhotoFiles.new)
      ..registerLazySingleton<PhotosRepository>(
        () => switch (mode) {
          DataMode.mock => MockPhotosRepository(),
          DataMode.local => LocalPhotosRepository(locator<AppDatabase>().photosDao, locator()),
        },
      )
      ..registerLazySingleton<PhotoCamera>(
        () => switch (mode) {
          DataMode.mock => const NoCamera(),
          DataMode.local => const PhoneCamera(),
        },
      )
      ..registerFactory<PhotosCubit>(() => PhotosCubit(locator(), locator()));
  }
}
