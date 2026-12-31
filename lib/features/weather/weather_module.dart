import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/weather/data/mock_weather_repository.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';

/// Sample weather in both modes until a weather service is chosen.
class WeatherModule implements FeatureModule {
  const WeatherModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<WeatherRepository>(MockWeatherRepository.new)
      ..registerFactory<WeatherCubit>(() => WeatherCubit(locator()));
  }
}
