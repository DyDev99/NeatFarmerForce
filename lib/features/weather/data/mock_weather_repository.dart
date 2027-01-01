import 'dart:math' as math;

import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// Invented weather for tests and for the browser: a dry week with one rainy
/// afternoon in three days.
class MockWeatherRepository implements WeatherRepository {
  MockWeatherRepository({this.latency = AppConstants.mockLatency});

  final Duration latency;
  MapPoint? _chosen;

  @override
  Future<MapPoint?> chosenPlace() async => _chosen;

  @override
  Future<void> choosePlace(MapPoint place) async => _chosen = place;

  @override
  Future<WeatherReport?> saved(MapPoint place) async => null;

  @override
  Future<WeatherReport> load(MapPoint place) async {
    await Future<void>.delayed(latency);
    return sampleReport(AppClock.cambodia());
  }
}

/// The chance of rain in the afternoon, by days from today.
const Map<int, int> _rain = <int, int>{3: 70, 4: 20, 9: 30, 10: 60, 11: 25, 15: 20};

WeatherReport sampleReport(DateTime now) {
  DayForecast day(int after) {
    final DateTime date = WeatherReport.dayAfter(now, after);
    final int chance = _rain[after] ?? 0;
    final double high = chance >= 50 ? 30 : 33;
    HourForecast hour(int h) {
      final bool wet = h >= 13 && h < 17;
      // Coolest at 5:00, hottest at 14:00.
      final double warmth = (1 - math.cos((h - 5) % 24 / 18 * 2 * math.pi)) / 2;
      final double degrees = 23 + (high - 23) * (h < 23 && h >= 5 ? warmth : 0);
      return HourForecast(
        at: DateTime(date.year, date.month, date.day, h),
        degrees: degrees,
        feelsLike: degrees + 2,
        humidity: 82 - 30 * (degrees - 23) / 10,
        rainChance: wet ? chance : math.min(chance, 5),
        rainMm: wet && chance >= 50 ? 2 : 0,
        code: wet && chance >= 50
            ? 61
            : chance >= 20
            ? 3
            : 1,
        windKmh: h >= 10 && h < 16 ? 18 : 9,
        gustKmh: h >= 10 && h < 16 ? 28 : 15,
        et0Mm: h >= 7 && h < 17 ? .45 : 0,
        soilMoisture: .21,
      );
    }

    return DayForecast(
      date: date,
      high: high,
      low: 23,
      rainChance: chance,
      rainMm: chance >= 50 ? 8 : 0,
      code: chance >= 50 ? 61 : 1,
      windKmh: 18,
      gustKmh: 28,
      uv: 8,
      et0Mm: 4.5,
      sunrise: DateTime(date.year, date.month, date.day, 6, 21),
      sunset: DateTime(date.year, date.month, date.day, 17, 50),
      hours: <HourForecast>[for (int h = 0; h < 24; h++) hour(h)],
    );
  }

  final DateTime monday = WeatherReport.dayAfter(now.dayOnly, 1 - now.weekday);
  return WeatherReport(
    loadedAt: now,
    days: <DayForecast>[for (int i = -7; i < 16; i++) day(i)],
    weeks: <DateTime, RainOutlook>{
      for (int w = 0; w < 6; w++)
        WeatherReport.dayAfter(monday, w * 7): w == 4 ? RainOutlook.wetter : RainOutlook.normal,
    },
  );
}
