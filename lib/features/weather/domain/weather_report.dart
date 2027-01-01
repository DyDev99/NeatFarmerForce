import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';

/// English text with places for values. Show it with `context.words`, which
/// also translates it. A [DateTime] in the values becomes the weekday.
typedef Words = (String text, Map<String, Object> values);

enum Sky {
  sun('Sunny'),
  night('Clear'),
  cloud('Cloudy'),
  rain('Rain'),
  storm('Thunderstorm');

  const Sky(this.label);

  final String label;

  String get picture => 'assets/pictures/weather_$name.svg';
}

/// The hour that starts [at]. All times are those of a clock in Cambodia.
///
/// Null means that the service did not say. It is never shown as zero.
class HourForecast extends Equatable {
  const HourForecast({
    required this.at,
    this.degrees,
    this.feelsLike,
    this.humidity,
    this.rainChance,
    this.rainMm,
    this.code,
    this.windKmh,
    this.gustKmh,
    this.et0Mm,
    this.soilMoisture,
  });

  final DateTime at;
  final double? degrees;
  final double? feelsLike;

  /// Percent.
  final double? humidity;

  /// Percent, and millimetres that fall until the next hour.
  final int? rainChance;
  final double? rainMm;

  /// What the sky does, as a WMO number.
  final int? code;
  final double? windKmh;
  final double? gustKmh;

  /// Water that the soil and short grass lose, in millimetres.
  final double? et0Mm;

  /// Water in the soil 3 to 9 cm deep, as a share of its volume.
  final double? soilMoisture;

  Sky get sky => WeatherAdvice.skyOfHour(this);

  @override
  List<Object?> get props => <Object?>[
    at,
    degrees,
    feelsLike,
    humidity,
    rainChance,
    rainMm,
    code,
    windKmh,
    gustKmh,
    et0Mm,
    soilMoisture,
  ];
}

class DayForecast extends Equatable {
  const DayForecast({
    required this.date,
    this.high,
    this.low,
    this.rainChance,
    this.rainMm,
    this.code,
    this.windKmh,
    this.gustKmh,
    this.uv,
    this.et0Mm,
    this.sunrise,
    this.sunset,
    this.hours = const <HourForecast>[],
  });

  final DateTime date;
  final double? high;
  final double? low;
  final int? rainChance;
  final double? rainMm;
  final int? code;
  final double? windKmh;
  final double? gustKmh;
  final double? uv;
  final double? et0Mm;
  final DateTime? sunrise;
  final DateTime? sunset;
  final List<HourForecast> hours;

  /// Enough to draw the day. A day without it counts as not known.
  bool get isKnown => rainMm != null && high != null;

  Sky get sky => WeatherAdvice.skyOfDay(this);

  /// When it rains, in a few words.
  String get words {
    if (!WeatherAdvice.isRainyDay(this)) {
      return sky == Sky.cloud ? 'Cloudy' : 'Dry';
    }
    final Iterable<HourForecast> wet = hours.where(WeatherAdvice.isWet);
    if (wet.isEmpty) {
      return 'Rain at times';
    }
    return wet.every((HourForecast h) => h.at.hour >= 12)
        ? 'Rain after noon'
        : wet.every((HourForecast h) => h.at.hour < 12)
        ? 'Rain before noon'
        : 'Rain at times';
  }

  @override
  List<Object?> get props => <Object?>[
    date,
    high,
    low,
    rainChance,
    rainMm,
    code,
    windKmh,
    gustKmh,
    uv,
    et0Mm,
    sunrise,
    sunset,
    hours,
  ];
}

/// How much rain a week far away brings. More is not known that early.
enum RainOutlook {
  wetter('Wetter than usual'),
  normal('About as usual'),
  drier('Drier than usual'),
  unknown('Not known yet');

  const RainOutlook(this.label);

  final String label;
}

/// The weather of one place, as a service sent it. What it means now is worked
/// out when a page asks, so it stays right while the hours pass.
class WeatherReport extends Equatable {
  const WeatherReport({
    required this.loadedAt,
    required this.days,
    this.weeks = const <DateTime, RainOutlook>{},
  });

  /// When this phone got the report, on a clock in Cambodia.
  final DateTime loadedAt;

  /// In order. The last week comes first, then today.
  final List<DayForecast> days;

  /// The outlook by the Monday of each week.
  final Map<DateTime, RainOutlook> weeks;

  /// A younger report is not asked for again.
  static const Duration freshFor = Duration(hours: 3);

  Duration _age(DateTime now) => now.difference(loadedAt);

  bool isFresh(DateTime now) => !_age(now).isNegative && _age(now) < freshFor;

  /// Too old to decide on, such as when to spray. Also when the clock of the
  /// phone was set back, because then nobody knows how old it is.
  bool isOld(DateTime now) => _age(now) > WeatherAdvice.oldAfter || _age(now).inHours < 0;

  DayForecast? dayOf(DateTime time) {
    for (final DayForecast d in days) {
      if (d.date.isSameDay(time)) {
        return d;
      }
    }
    return null;
  }

  /// Days from today, [count] of them. Days that the service left out are
  /// missing.
  List<DayForecast> next(DateTime now, int count) => <DayForecast>[
    for (int i = 0; i < count; i++) ?dayOf(dayAfter(now, i)),
  ];

  static DateTime dayAfter(DateTime day, int n) => DateTime(day.year, day.month, day.day + n);

  /// The hour that [now] is in, or null when it is not known.
  HourForecast? hourOf(DateTime now) {
    for (final HourForecast h in dayOf(now)?.hours ?? const <HourForecast>[]) {
      if (h.at.hour == now.hour) {
        return h;
      }
    }
    return null;
  }

  /// [count] hours from the one that [from] is in.
  List<HourForecast> hoursFrom(DateTime from, int count) => <HourForecast>[
    for (int i = 0; i < count; i++)
      ?hourOf(DateTime(from.year, from.month, from.day, from.hour + i)),
  ];

  RainOutlook outlookOf(DateTime day) =>
      weeks[DateTime(day.year, day.month, day.day - day.weekday + 1)] ?? RainOutlook.unknown;

  /// Rain of the seven days before today, or null when a day is missing.
  double? rainLastWeek(DateTime now) {
    double sum = 0;
    for (int i = 1; i <= 7; i++) {
      final double? mm = dayOf(dayAfter(now, -i))?.rainMm;
      if (mm == null) {
        return null;
      }
      sum += mm;
    }
    return sum;
  }

  HourForecast? nextRain(DateTime now) {
    for (final HourForecast h in dayOf(now)?.hours ?? const <HourForecast>[]) {
      if (h.at.hour >= now.hour && WeatherAdvice.isWet(h)) {
        return h;
      }
    }
    return null;
  }

  /// One line for the home page and the farm page.
  Words short(DateTime now) {
    final HourForecast? rain = nextRain(now);
    if (rain == null) {
      return hourOf(now)?.rainMm == null
          ? ('We do not know', const <String, Object>{})
          : ('No rain expected today', const <String, Object>{});
    }
    return rain.at.hour == now.hour
        ? ('Rain likely now', const <String, Object>{})
        : ('Rain likely from {time}', <String, Object>{'time': WeatherAdvice.clock(rain.at.hour)});
  }

  /// Millimetres that will probably fall in the next 24 hours. Zero when that
  /// is not known.
  double rainSoon(DateTime now) =>
      isOld(now) ? 0 : WeatherAdvice.rainOf(hoursFrom(now, 24), need: 24) ?? 0;

  @override
  List<Object?> get props => <Object?>[loadedAt, days, weeks];
}

abstract interface class WeatherRepository {
  /// Asks the service. Keeps the answer on the phone.
  Future<WeatherReport> load(MapPoint place);

  /// The last report that this phone got for [place]. Needs no internet.
  Future<WeatherReport?> saved(MapPoint place);

  /// The place of the phone that the farmer chose for the weather.
  Future<MapPoint?> chosenPlace();
  Future<void> choosePlace(MapPoint place);
}

/// The weather service said no.
class WeatherProblem implements Exception {
  const WeatherProblem(this.status);

  final int status;

  @override
  String toString() => 'The weather service answered $status';
}
