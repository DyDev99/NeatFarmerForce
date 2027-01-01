import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/weather/data/mock_weather_repository.dart';
import 'package:nff_farmer_app/features/weather/data/open_meteo_weather_repository.dart';
import 'package:nff_farmer_app/features/weather/data/phone_notices.dart';
import 'package:nff_farmer_app/features/weather/data/weather_notices.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_notice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';

class WeatherModule implements FeatureModule {
  const WeatherModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<WeatherRepository>(
        () => switch (mode) {
          DataMode.mock => MockWeatherRepository(),
          DataMode.local => OpenMeteoWeatherRepository(
            locator<AppDatabase>().settingsDao,
            locator<AppDatabase>().weatherDao,
          ),
        },
      )
      ..registerLazySingleton<NoticeSender>(
        () => switch (mode) {
          DataMode.mock => MockNotices(),
          DataMode.local => PhoneNotices(),
        },
      )
      ..registerFactory<WeatherCubit>(() => WeatherCubit(locator()));
    if (mode == DataMode.local) {
      locator.registerLazySingleton<WeatherNotices>(
        () => WeatherNotices(
          notes: locator<AppDatabase>().settingsDao,
          settings: locator(),
          farms: locator(),
          weather: locator(),
          sender: locator(),
        ),
      );
    }
  }
}
