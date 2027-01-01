import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

// MUST BE CHECKED BY AN AGRONOMIST before farmers rely on it.
//
// Every rule and every limit of the weather advice is in this file, and
// nowhere else. Missing or old numbers never give "Good".

enum WorkFit {
  good('Good'),
  careful('Be careful'),
  wait('Wait'),
  unknown('We do not know');

  const WorkFit(this.label);

  final String label;
}

enum WeatherWork {
  spray('Spray', 'spray'),
  water('Water', 'water'),
  fertilizer('Fertilizer', 'feed'),
  dry('Harvest and dry', 'harvest');

  const WeatherWork(this.label, this._picture);

  final String label;
  final String _picture;

  String get picture => 'assets/pictures/work_$_picture.svg';
}

/// What one kind of work is like, when it is best, and why.
class WorkAdvice extends Equatable {
  const WorkAdvice({
    required this.work,
    required this.fit,
    required this.reason,
    this.best,
    this.hours = const <WorkFit>[],
  });

  final WeatherWork work;
  final WorkFit fit;

  /// The best hours, such as `Now until 10:00`.
  final Words? best;
  final Words reason;

  /// For spraying, from 6:00 to 18:00, hour by hour.
  final List<WorkFit> hours;

  @override
  List<Object?> get props => <Object?>[work, fit, best?.$1, best?.$2, reason.$1, reason.$2, hours];
}

/// Why an hour is not good for spraying.
enum SprayProblem {
  rain('Rain comes too soon.', 'After that it may rain.'),
  still('The air is too still. Spray can drift far.', 'After that the air is too still.'),
  wind('The wind is too strong.', 'After that the wind is too strong.'),
  damp('The air is too damp.', 'After that the air is too damp.'),
  hot('The air is too hot and dry.', 'After that the air is too hot and dry.'),
  warm('The air is hot and dry. Drops dry quickly.', 'After that the air is hot and dry.'),
  missing('Some numbers are missing.', 'After that we do not know.');

  const SprayProblem(this.now, this.later);

  final String now;
  final String later;
}

/// Something in the next hours that a farmer should prepare for. It is read
/// from the forecast and is not an official warning.
enum HintKind {
  heavyRain('Heavy rain from {time}', 'Heavy rain on {day} from {time}'),
  storm('Thunderstorm from {time}', 'Thunderstorm on {day} from {time}'),
  wind('Strong wind from {time}', 'Strong wind on {day} from {time}'),
  heat('Very hot from {time}', 'Very hot on {day} from {time}');

  const HintKind(this.today, this.later);

  final String today;
  final String later;
}

class WeatherHint extends Equatable {
  const WeatherHint({required this.kind, required this.at, required this.text});

  final HintKind kind;
  final DateTime at;
  final Words text;

  Words title(DateTime now) => (
    at.isSameDay(now) ? kind.today : kind.later,
    <String, Object>{'time': WeatherAdvice.clock(at.hour), if (!at.isSameDay(now)) 'day': at},
  );

  @override
  List<Object?> get props => <Object?>[kind, at, text.$1, text.$2];
}

abstract final class WeatherAdvice {
  // ------------------------------------------------------------- the limits

  /// An older forecast gives no advice.
  static const Duration oldAfter = Duration(hours: 24);

  /// An hour counts as wet from this chance, in percent, or this many mm.
  static const int wetChance = 40;
  static const double wetMm = .5;

  /// A whole day is a rainy one from this chance with this rain, or from
  /// [rainyDaySureMm] whatever the chance.
  static const int rainyDayChance = 50;
  static const double rainyDayMm = 1;
  static const double rainyDaySureMm = 5;
  static const int cloudyChance = 20;

  /// Spraying, in km/h and in degrees of Delta T. The ends are still good.
  static const double sprayWindMin = 3;
  static const double sprayWindMax = 15;
  static const double deltaTMin = 2;
  static const double deltaTGood = 8;
  static const double deltaTMax = 10;
  static const int sprayDryHours = 6;
  static const int morning = 6;
  static const int evening = 18;

  /// Watering looks this many days ahead.
  static const int waterDays = 3;

  /// How much water a grown crop uses, as a part of ET0 (FAO-56, rounded).
  static const Map<Crop, double> cropWater = <Crop, double>{
    Crop.rice: 1.2,
    Crop.corn: 1.2,
    Crop.banana: 1.1,
    Crop.cassava: .8,
    Crop.vegetables: 1.05,
    Crop.mango: .85,
    Crop.pepper: 1.05,
    Crop.cashew: .9,
    Crop.beans: 1.15,
  };

  /// A flooded field also loses water into the ground, in mm a day.
  static const double floodedLossMm = 3;

  /// More rain than this in [waterDays] can overfill a flooded field.
  static const double floodedTooMuchMm = 50;

  /// Rice stands dry for this many days before the harvest.
  static const int riceDryDays = 14;

  /// Rain in the next 24 hours that washes fertilizer away, and rain that may.
  static const double washAwayMm = 10;
  static const double washSomeMm = 5;

  /// Dry days in a row for the harvest and for drying grain.
  static const int dryDaysGood = 3;
  static const int dryDaysCareful = 2;
  static const double dryDayMm = 1;

  /// Hints for the next 24 hours.
  static const double heavyDayMm = 35;
  static const double heavyHourMm = 15;
  static const double strongWindKmh = 39;
  static const double strongGustKmh = 60;
  static const int stormChance = 50;
  static const double veryHotFeels = 41;

  /// A week is wetter or drier when it is this many mm and this part away from
  /// the usual rain.
  static const double outlookMm = 5;
  static const double outlookPart = .3;

  /// Days from today with a forecast, and with one that may still change.
  static const int sureDays = 7;
  static const int forecastDays = 16;

  // ------------------------------------------------------------------- rain

  static bool isWet(HourForecast h) => (h.rainChance ?? 0) >= wetChance || (h.rainMm ?? 0) >= wetMm;

  /// Millimetres of the wet [hours], or null when one of the [need] hours is
  /// missing.
  static double? rainOf(List<HourForecast> hours, {required int need}) {
    if (hours.length < need || hours.any((HourForecast h) => h.rainMm == null)) {
      return null;
    }
    return hours.where(isWet).fold<double>(0, (double s, HourForecast h) => s + h.rainMm!);
  }

  static bool isRainyDay(DayForecast d) {
    final double mm = d.rainMm ?? 0;
    return mm >= rainyDaySureMm || (mm >= rainyDayMm && (d.rainChance ?? 100) >= rainyDayChance);
  }

  static bool isDryDay(DayForecast d) =>
      d.isKnown && d.rainMm! < dryDayMm && (d.rainChance ?? 100) < wetChance;

  // -------------------------------------------------------------------- sky

  static bool _thunder(int? code) => code != null && code >= 95;
  static bool _grey(int? code) => code == 3 || code == 45 || code == 48;
  static bool _light(HourForecast h) => h.at.hour >= morning && h.at.hour < evening;

  static Sky skyOfHour(HourForecast h) {
    if (isWet(h)) {
      return _thunder(h.code) ? Sky.storm : Sky.rain;
    }
    if (_grey(h.code) || (h.rainChance ?? 0) >= cloudyChance) {
      return Sky.cloud;
    }
    return _light(h) ? Sky.sun : Sky.night;
  }

  static Sky skyOfDay(DayForecast d) {
    if (isRainyDay(d)) {
      return _thunder(d.code) ? Sky.storm : Sky.rain;
    }
    final Iterable<HourForecast> light = d.hours.where(_light);
    final int grey = light.where((HourForecast h) => _grey(h.code)).length;
    return (d.rainChance ?? 0) >= cloudyChance || grey * 2 > light.length ? Sky.cloud : Sky.sun;
  }

  /// [usual] is the rain of this week in most years, [change] how far this
  /// year is away from it.
  static RainOutlook outlook({required double? usual, required double? change}) {
    if (usual == null || change == null) {
      return RainOutlook.unknown;
    }
    final double limit = math.max(outlookMm, usual * outlookPart);
    return change >= limit
        ? RainOutlook.wetter
        : change <= -limit
        ? RainOutlook.drier
        : RainOutlook.normal;
  }

  // --------------------------------------------------------------- spraying

  /// Air temperature minus wet bulb temperature, after Stull (2011). It tells
  /// how fast small drops dry.
  static double deltaT(double degrees, double humidity) {
    final double rh = humidity.clamp(0, 100).toDouble();
    final double wetBulb =
        degrees * math.atan(.151977 * math.sqrt(rh + 8.313659)) +
        math.atan(degrees + rh) -
        math.atan(rh - 1.676331) +
        .00391838 * math.pow(rh, 1.5) * math.atan(.023101 * rh) -
        4.686035;
    return math.max(0, degrees - wetBulb);
  }

  /// The rule for one hour. Null for the problem means good.
  static (WorkFit, SprayProblem?) sprayRule({
    required double? windKmh,
    required double? deltaT,
    required bool? rainSoon,
  }) {
    // One clear "no" is enough, also when other numbers are missing.
    if (rainSoon ?? false) {
      return (WorkFit.wait, SprayProblem.rain);
    }
    if (windKmh != null && windKmh < sprayWindMin) {
      return (WorkFit.wait, SprayProblem.still);
    }
    if (windKmh != null && windKmh > sprayWindMax) {
      return (WorkFit.wait, SprayProblem.wind);
    }
    if (deltaT != null && deltaT < deltaTMin) {
      return (WorkFit.wait, SprayProblem.damp);
    }
    if (deltaT != null && deltaT > deltaTMax) {
      return (WorkFit.wait, SprayProblem.hot);
    }
    if (windKmh == null || deltaT == null || rainSoon == null) {
      return (WorkFit.unknown, SprayProblem.missing);
    }
    return deltaT > deltaTGood ? (WorkFit.careful, SprayProblem.warm) : (WorkFit.good, null);
  }

  /// Is rain expected in these hours? Null when that is not known.
  static bool? rainIn(List<HourForecast> hours, int need) => hours.any(isWet)
      ? true
      : hours.length < need ||
            hours.any((HourForecast h) => h.rainMm == null || h.rainChance == null)
      ? null
      : false;

  static (WorkFit, SprayProblem?) _sprayHour(WeatherReport report, DateTime at) {
    final HourForecast? h = report.hourOf(at);
    final double? degrees = h?.degrees;
    final double? humidity = h?.humidity;
    return sprayRule(
      windKmh: h?.windKmh,
      deltaT: degrees == null || humidity == null ? null : deltaT(degrees, humidity),
      rainSoon: rainIn(report.hoursFrom(at, sprayDryHours), sprayDryHours),
    );
  }

  static WorkAdvice _spray(WeatherReport report, DateTime day, DateTime now) {
    const WeatherWork work = WeatherWork.spray;
    final bool today = day.isSameDay(now);
    List<(WorkFit, SprayProblem?)> hoursOf(DateTime d) => <(WorkFit, SprayProblem?)>[
      for (int h = morning; h < evening; h++)
        _sprayHour(report, DateTime(d.year, d.month, d.day, h)),
    ];
    Words? nextDay() {
      for (int i = 1; i < sureDays; i++) {
        final DateTime next = WeatherReport.dayAfter(day, i);
        if (hoursOf(next).any(((WorkFit, SprayProblem?) h) => h.$1 == WorkFit.good)) {
          return ('Wait until {day}', <String, Object>{'day': next});
        }
      }
      return null;
    }

    if (today && now.hour >= evening) {
      return WorkAdvice(
        work: work,
        fit: WorkFit.wait,
        best: nextDay(),
        reason: const ('It is too dark now.', <String, Object>{}),
      );
    }
    final List<(WorkFit, SprayProblem?)> hours = hoursOf(day);
    final List<WorkFit> bars = <WorkFit>[for (final (WorkFit f, _) in hours) f];
    final int start = today ? math.max(morning, now.hour) - morning : 0;
    final (WorkFit first, SprayProblem? problem) = hours[start];

    (int, int)? run(WorkFit fit) {
      final int from = bars.indexOf(fit, start);
      if (from < 0) {
        return null;
      }
      int to = from;
      while (to < bars.length && bars[to] == fit) {
        to++;
      }
      return (from, to);
    }

    WorkAdvice said(WorkFit fit, (int, int) r, String reason) => WorkAdvice(
      work: work,
      fit: fit,
      best: _between(r.$1 + morning, r.$2 + morning, now: today ? now.hour : null),
      reason: (reason, const <String, Object>{}),
      hours: bars,
    );

    final (int, int)? good = run(WorkFit.good);
    if (good != null && (!today || good.$1 == start)) {
      return said(
        WorkFit.good,
        good,
        good.$2 == hours.length ? 'Light wind and no rain.' : hours[good.$2].$2!.later,
      );
    }
    final (int, int)? careful = run(WorkFit.careful);
    if (good == null && careful != null && (!today || careful.$1 == start)) {
      return said(WorkFit.careful, careful, SprayProblem.warm.now);
    }
    // Not now. The best hours tell when it gets better.
    if (first == WorkFit.unknown) {
      return _unknown(work);
    }
    if (good ?? careful case final (int, int) later) {
      return said(first == WorkFit.careful ? first : WorkFit.wait, later, problem!.now);
    }
    if (bars.skip(start).contains(WorkFit.unknown)) {
      return _unknown(work);
    }
    return WorkAdvice(
      work: work,
      fit: WorkFit.wait,
      best: today ? nextDay() : null,
      reason: (problem!.now, const <String, Object>{}),
      hours: bars,
    );
  }

  // --------------------------------------------------------------- watering

  /// Good means that the plants need water and the rain does not bring it.
  static WorkFit waterRule({required double rainMm, required double needMm}) => rainMm >= needMm
      ? WorkFit.wait
      : rainMm >= needMm / 2
      ? WorkFit.careful
      : WorkFit.good;

  /// Rice stands in water on low land and beside a river. On high land it
  /// lives on rain, like any other crop.
  static bool isFlooded(Farm farm) =>
      farm.crop == Crop.rice && (farm.land == LandKind.low || farm.land == LandKind.river);

  /// Rain or ET0 that a field needs in [waterDays].
  static double waterNeed(double et0Mm, Farm? farm) =>
      et0Mm * (farm == null ? 1 : cropWater[farm.crop]!) +
      (farm != null && isFlooded(farm) ? floodedLossMm * waterDays : 0);

  static WorkAdvice _water(WeatherReport report, DateTime day, DateTime now, Farm? farm) {
    const WeatherWork work = WeatherWork.water;
    final bool flooded = farm != null && isFlooded(farm);
    if (flooded) {
      final int? grown = farm.dayOf(day);
      if (grown != null && grown >= farm.crop.daysToHarvest! - riceDryDays) {
        return const WorkAdvice(
          work: work,
          fit: WorkFit.wait,
          reason: ('The harvest is near. Keep the field dry.', <String, Object>{}),
        );
      }
    }
    final List<double?> et0 = <double?>[
      for (int i = 0; i < waterDays; i++) report.dayOf(WeatherReport.dayAfter(day, i))?.et0Mm,
    ];
    final int from = day.isSameDay(now) ? now.hour : 0;
    final int count = waterDays * 24 - from;
    final double? rain = rainOf(
      report.hoursFrom(DateTime(day.year, day.month, day.day, from), count),
      need: count,
    );
    if (rain == null || et0.contains(null)) {
      return _unknown(work);
    }
    final double need = waterNeed(et0.fold<double>(0, (double s, double? d) => s + d!), farm);
    final WorkFit fit = waterRule(rainMm: rain, needMm: need);
    final Map<String, Object> mm = <String, Object>{'mm': rain.round()};
    return WorkAdvice(
      work: work,
      fit: fit,
      best: fit == WorkFit.wait
          ? null
          : flooded
          ? const ('Any time today', <String, Object>{})
          : const ('Before 9:00 or after 16:00', <String, Object>{}),
      reason: switch (fit) {
        WorkFit.wait when flooded && rain >= floodedTooMuchMm => (
          'About {mm} mm of rain in 3 days. Be ready to let water out.',
          mm,
        ),
        WorkFit.wait => ('Rain brings enough: about {mm} mm in 3 days.', mm),
        WorkFit.careful => ('Give only a little. About {mm} mm of rain in 3 days.', mm),
        _ => ('Too little rain in the next 3 days.', const <String, Object>{}),
      },
    );
  }

  // ------------------------------------------------------------- fertilizer

  static WorkFit fertilizerRule(double rainMm) => rainMm >= washAwayMm
      ? WorkFit.wait
      : rainMm >= washSomeMm
      ? WorkFit.careful
      : WorkFit.good;

  static WorkAdvice _fertilizer(WeatherReport report, DateTime day, DateTime now) {
    const WeatherWork work = WeatherWork.fertilizer;
    final bool today = day.isSameDay(now);
    final bool over = today && now.hour >= evening;
    final DateTime d = over ? WeatherReport.dayAfter(day, 1) : day;
    final int start = today && !over ? math.max(morning, now.hour) : morning;
    final DateTime from = DateTime(d.year, d.month, d.day, start);
    final List<HourForecast> hours = report.hoursFrom(from, 24);
    final double? rain = rainOf(hours, need: 24);
    if (rain == null) {
      return _unknown(work);
    }
    final Map<String, Object> mm = <String, Object>{'mm': rain.round()};
    final WorkFit fit = fertilizerRule(rain);
    if (fit == WorkFit.wait) {
      return WorkAdvice(
        work: work,
        fit: fit,
        reason: ('About {mm} mm of rain washes it away.', mm),
      );
    }
    final int dry = hours.takeWhile((HourForecast h) => !isWet(h)).length;
    if (dry == 0) {
      return const WorkAdvice(
        work: work,
        fit: WorkFit.careful,
        reason: ('It may rain now. Wait until it stops.', <String, Object>{}),
      );
    }
    return WorkAdvice(
      work: work,
      fit: fit,
      best: over
          ? ('{day} morning', <String, Object>{'day': d})
          : _between(start, math.min(evening, start + dry), now: today ? now.hour : null),
      reason: fit == WorkFit.careful
          ? ('About {mm} mm of rain comes after it.', mm)
          : const ('No heavy rain in 24 hours.', <String, Object>{}),
    );
  }

  // ----------------------------------------------------- harvest and drying

  static WorkFit dryRule(int dryDays) => dryDays >= dryDaysGood
      ? WorkFit.good
      : dryDays >= dryDaysCareful
      ? WorkFit.careful
      : WorkFit.wait;

  static WorkAdvice _dry(WeatherReport report, DateTime day, DateTime now) {
    const WeatherWork work = WeatherWork.dry;
    final bool over = day.isSameDay(now) && now.hour >= evening;
    final DateTime first = over ? WeatherReport.dayAfter(day, 1) : day;

    /// Dry days in a row from [from], and the day that ends them. Null when a
    /// number is missing before that.
    (int, DateTime?)? inARow(DateTime from) {
      for (int i = 0; i < dryDaysGood; i++) {
        final DateTime d = WeatherReport.dayAfter(from, i);
        final int start = d.isSameDay(now) ? now.hour : 0;
        final List<HourForecast> hours = report.hoursFrom(
          DateTime(d.year, d.month, d.day, start),
          24 - start,
        );
        if (hours.any(isWet) ||
            hours.fold<double>(0, (double s, HourForecast h) => s + (h.rainMm ?? 0)) >= dryDayMm) {
          return (i, d);
        }
        if (rainIn(hours, 24 - start) == null) {
          return null;
        }
      }
      return (dryDaysGood, null);
    }

    final (int, DateTime?)? row = inARow(first);
    if (row == null) {
      return _unknown(work);
    }
    final WorkFit fit = dryRule(row.$1);
    if (fit == WorkFit.wait) {
      Words? better;
      for (int i = 1; i < sureDays && better == null && day.isSameDay(now); i++) {
        final DateTime next = WeatherReport.dayAfter(first, i);
        if ((inARow(next)?.$1 ?? 0) >= dryDaysCareful) {
          better = ('Wait until {day}', <String, Object>{'day': next});
        }
      }
      return WorkAdvice(
        work: work,
        fit: fit,
        best: better,
        reason: ('Rain may come on {day}.', <String, Object>{'day': row.$2!}),
      );
    }
    return WorkAdvice(
      work: work,
      fit: fit,
      best: over
          ? (
              '{day} from {from} to {to}',
              <String, Object>{'day': first, 'from': clock(9), 'to': clock(15)},
            )
          : const ('From {from} to {to}', <String, Object>{'from': '9:00', 'to': '15:00'}),
      reason: fit == WorkFit.good
          ? const ('3 dry days in a row.', <String, Object>{})
          : ('2 dry days. Rain may come on {day}.', <String, Object>{'day': row.$2!}),
    );
  }

  // -------------------------------------------------------------------- all

  /// The four kinds of work on [day], seen from [now]. The weather of a day
  /// that may still change is never called good.
  static List<WorkAdvice> forDay(WeatherReport report, DateTime day, DateTime now, {Farm? farm}) {
    if (report.isOld(now)) {
      return <WorkAdvice>[
        for (final WeatherWork w in WeatherWork.values)
          WorkAdvice(
            work: w,
            fit: WorkFit.unknown,
            reason: const ('The forecast is old.', <String, Object>{}),
          ),
      ];
    }
    final bool mayChange = (day.dayOnly.difference(now.dayOnly).inHours / 24).round() >= sureDays;
    return <WorkAdvice>[
      for (final WorkAdvice a in <WorkAdvice>[
        _spray(report, day, now),
        _water(report, day, now, farm),
        _fertilizer(report, day, now),
        _dry(report, day, now),
      ])
        if (mayChange && a.fit == WorkFit.good)
          WorkAdvice(
            work: a.work,
            fit: WorkFit.careful,
            best: a.best,
            reason: const ('Looks good, but may change.', <String, Object>{}),
          )
        else
          a,
    ];
  }

  static WorkAdvice sprayToday(WeatherReport report, DateTime now) =>
      forDay(report, now, now).first;

  static WorkAdvice _unknown(WeatherWork work) => WorkAdvice(
    work: work,
    fit: WorkFit.unknown,
    reason: const ('Some numbers are missing.', <String, Object>{}),
  );

  // ------------------------------------------------------------------ hints

  /// What to prepare for in the 24 hours from [from], the worst first. An old
  /// report, or missing numbers, give none.
  static List<WeatherHint> hints(WeatherReport report, DateTime from) {
    if (report.isOld(from)) {
      return const <WeatherHint>[];
    }
    return hintsIn(report.hoursFrom(from, 24));
  }

  static List<WeatherHint> hintsIn(List<HourForecast> hours) {
    final List<HourForecast> wet = hours.where(isWet).toList();
    final double rain = wet.fold<double>(0, (double s, HourForecast h) => s + (h.rainMm ?? 0));
    final HourForecast? burst = _first(hours, (HourForecast h) => (h.rainMm ?? 0) >= heavyHourMm);
    final HourForecast? storm = _first(
      hours,
      (HourForecast h) => _thunder(h.code) && (h.rainChance ?? 0) >= stormChance,
    );
    final HourForecast? wind = _first(
      hours,
      (HourForecast h) => (h.windKmh ?? 0) >= strongWindKmh || (h.gustKmh ?? 0) >= strongGustKmh,
    );
    final HourForecast? heat = _first(
      hours,
      (HourForecast h) => (h.feelsLike ?? 0) >= veryHotFeels,
    );
    int most(double? Function(HourForecast h) of) =>
        hours.fold<double>(0, (double m, HourForecast h) => math.max(m, of(h) ?? 0)).round();
    return <WeatherHint>[
      if (rain >= heavyDayMm || burst != null)
        WeatherHint(
          kind: HintKind.heavyRain,
          at: (rain >= heavyDayMm ? wet.first : burst!).at,
          text: (
            'About {mm} mm in 24 hours. Bring grain and tools inside.',
            <String, Object>{'mm': rain.round()},
          ),
        ),
      if (storm != null)
        WeatherHint(
          kind: HintKind.storm,
          at: storm.at,
          text: const ('Stay away from trees, water and open fields.', <String, Object>{}),
        ),
      if (wind != null)
        WeatherHint(
          kind: HintKind.wind,
          at: wind.at,
          text: (
            'Gusts up to {n} km/h. Tie down what is loose.',
            <String, Object>{
              'n': math.max(
                most((HourForecast h) => h.gustKmh),
                most((HourForecast h) => h.windKmh),
              ),
            },
          ),
        ),
      if (heat != null)
        WeatherHint(
          kind: HintKind.heat,
          at: heat.at,
          text: (
            'It feels like {n}°. Rest in the shade and drink water.',
            <String, Object>{'n': most((HourForecast h) => h.feelsLike)},
          ),
        ),
    ];
  }

  static HourForecast? _first(List<HourForecast> hours, bool Function(HourForecast h) test) {
    for (final HourForecast h in hours) {
      if (test(h)) {
        return h;
      }
    }
    return null;
  }

  // ------------------------------------------------------------------ words

  static String clock(int hour) => '$hour:00';

  static Words _between(int from, int to, {required int? now}) => from == now
      ? ('Now until {to}', <String, Object>{'to': clock(to)})
      : ('From {from} to {to}', <String, Object>{'from': clock(from), 'to': clock(to)});
}
