import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// Invented weather for the mockup. A real source needs a weather service.
class MockWeatherRepository implements WeatherRepository {
  const MockWeatherRepository({this.latency = AppConstants.mockLatency});

  final Duration latency;

  @override
  Future<WeatherReport> load() async {
    await Future<void>.delayed(latency);
    return WeatherReport(
      updated: '5:30',
      short: 'Dry all day. Light wind until 10:00',
      degrees: 33,
      rainChance: 0,
      windKmh: 9,
      sprayTitle: 'Now until 10:00',
      sprayNote: 'After that the wind is too strong. It is calm again from 16:00.',
      goodHours: <bool>[for (int hour = 6; hour < 18; hour++) hour < 10 || hour >= 16],
      days: const <DayForecast>[
        DayForecast(day: 'Thursday', sky: Sky.sun, words: 'Dry', degrees: 33),
        DayForecast(day: 'Friday', sky: Sky.sun, words: 'Dry', degrees: 34),
        DayForecast(day: 'Saturday', sky: Sky.rain, words: 'Rain after noon', degrees: 30),
        DayForecast(day: 'Sunday', sky: Sky.sun, words: 'Dry', degrees: 32),
      ],
    );
  }
}
