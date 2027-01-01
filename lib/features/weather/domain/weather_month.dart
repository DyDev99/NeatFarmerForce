import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// How much is known about a day.
enum DayLevel {
  forecast('Forecast'),
  mayChange('May change'),

  /// Only wetter or drier than usual. No numbers and no hours.
  outlook('Wetter or drier than usual');

  const DayLevel(this.label);

  final String label;
}

/// One day of the calendar.
class MonthDay extends Equatable {
  const MonthDay({required this.date, required this.level, this.forecast, this.outlook});

  final DateTime date;
  final DayLevel level;

  /// Null for a day far away.
  final DayForecast? forecast;

  /// Only for a day far away.
  final RainOutlook? outlook;

  @override
  List<Object?> get props => <Object?>[date, level, forecast, outlook];
}

/// Today and the next 30 days.
abstract final class WeatherMonth {
  static const int days = 31;

  /// Far days never carry a forecast, even if a service sent one.
  static List<MonthDay> of(WeatherReport report, DateTime now) => <MonthDay>[
    for (int i = 0; i < days; i++) _day(report, WeatherReport.dayAfter(now, i), i),
  ];

  static MonthDay _day(WeatherReport report, DateTime date, int i) {
    final DayForecast? f = i < WeatherAdvice.forecastDays ? report.dayOf(date) : null;
    return f != null && f.isKnown
        ? MonthDay(
            date: date,
            level: i < WeatherAdvice.sureDays ? DayLevel.forecast : DayLevel.mayChange,
            forecast: f,
          )
        : MonthDay(date: date, level: DayLevel.outlook, outlook: report.outlookOf(date));
  }

  /// The first line of the page: `Next 7 days: rain on 3 days.`, and when it
  /// is dry.
  static List<Words> summary(WeatherReport report, DateTime now) {
    final List<DayForecast> week = report
        .next(now, WeatherAdvice.sureDays)
        .where((DayForecast d) => d.isKnown)
        .toList();
    if (week.length < WeatherAdvice.sureDays) {
      return const <Words>[('We do not know all of the next 7 days.', <String, Object>{})];
    }
    final int rainy = week.where(WeatherAdvice.isRainyDay).length;
    final DayForecast? dry = week.where(WeatherAdvice.isDryDay).firstOrNull;
    return <Words>[
      switch (rainy) {
        0 => const ('Next 7 days: no rain expected.', <String, Object>{}),
        1 => const ('Next 7 days: rain on 1 day.', <String, Object>{}),
        WeatherAdvice.sureDays => const ('Next 7 days: rain every day.', <String, Object>{}),
        _ => ('Next 7 days: rain on {n} days.', <String, Object>{'n': rainy}),
      },
      if (rainy > 0 && dry != null) ('Dry on {day}.', <String, Object>{'day': dry.date}),
    ];
  }
}
