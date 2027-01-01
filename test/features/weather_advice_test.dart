import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

import '../support/weather.dart';

Farm _farm(Crop crop, {LandKind land = LandKind.low, DateTime? planted}) =>
    Farm(id: 'a', name: 'a', crop: crop, land: land, hectares: 1, plantedOn: planted);

void main() {
  final DateTime now = weatherNow;
  final DateTime today = DateTime(2027, 1, 6);

  WorkAdvice advice(WeatherWork work, WeatherReport r, {DateTime? at, DateTime? day, Farm? farm}) =>
      WeatherAdvice.forDay(
        r,
        day ?? at ?? now,
        at ?? now,
        farm: farm,
      ).singleWhere((WorkAdvice a) => a.work == work);

  group('Delta T', () {
    test('matches known wet bulb temperatures', () {
      // Stull (2011): 20 degrees and 50% have a wet bulb of 13.7.
      expect(WeatherAdvice.deltaT(20, 50), closeTo(6.3, .05));
      expect(WeatherAdvice.deltaT(30, 50), closeTo(7.7, .3));
      expect(WeatherAdvice.deltaT(30, 100), closeTo(0, .2));
      expect(WeatherAdvice.deltaT(35, 30), greaterThan(10));
    });
  });

  group('spraying, one hour', () {
    (WorkFit, SprayProblem?) rule({double? wind = 8, double? dt = 5, bool? rain = false}) =>
        WeatherAdvice.sprayRule(windKmh: wind, deltaT: dt, rainSoon: rain);

    for (final (double wind, WorkFit fit, SprayProblem? why) in <(double, WorkFit, SprayProblem?)>[
      (0, WorkFit.wait, SprayProblem.still),
      (2.99, WorkFit.wait, SprayProblem.still),
      (3, WorkFit.good, null),
      (15, WorkFit.good, null),
      (15.01, WorkFit.wait, SprayProblem.wind),
    ]) {
      test('wind of $wind km/h is ${fit.name}', () => expect(rule(wind: wind), (fit, why)));
    }

    for (final (double dt, WorkFit fit, SprayProblem? why) in <(double, WorkFit, SprayProblem?)>[
      (1.99, WorkFit.wait, SprayProblem.damp),
      (2, WorkFit.good, null),
      (8, WorkFit.good, null),
      (8.01, WorkFit.careful, SprayProblem.warm),
      (10, WorkFit.careful, SprayProblem.warm),
      (10.01, WorkFit.wait, SprayProblem.hot),
    ]) {
      test('Delta T of $dt is ${fit.name}', () => expect(rule(dt: dt), (fit, why)));
    }

    test('rain soon is always wait', () {
      expect(rule(rain: true), (WorkFit.wait, SprayProblem.rain));
    });

    test('a missing number is never good', () {
      expect(rule(wind: null).$1, WorkFit.unknown);
      expect(rule(dt: null).$1, WorkFit.unknown);
      expect(rule(rain: null).$1, WorkFit.unknown);
      expect(rule(wind: 20, dt: null).$1, WorkFit.wait);
    });
  });

  group('a wet hour', () {
    for (final (int chance, double mm, bool wet) in const <(int, double, bool)>[
      (39, .49, false),
      (40, 0, true),
      (0, .5, true),
    ]) {
      test('$chance% and $mm mm: $wet', () {
        expect(WeatherAdvice.isWet(hour(now, rainChance: chance, rainMm: mm)), wet);
      });
    }
  });

  group('spraying, a day', () {
    test('a calm dry day is good until the evening', () {
      final WorkAdvice a = advice(WeatherWork.spray, weather());
      expect(a.fit, WorkFit.good);
      expect(a.best, isNotNull);
      expect(a.best!.$1, 'Now until {to}');
      expect(a.best!.$2, <String, Object>{'to': '18:00'});
      expect(a.reason.$1, 'Light wind and no rain.');
      expect(a.hours, List<WorkFit>.filled(12, WorkFit.good));
    });

    test('it stops six hours before rain', () {
      // The hours 9:00 to 14:00 are six. Rain at 15:00 is the seventh.
      final WeatherReport r = weather(change: rainWhen((DateTime t) => t.hour == 15));
      final WorkAdvice a = advice(WeatherWork.spray, r);
      expect(a.best!.$2, <String, Object>{'to': '10:00'});
      expect(a.reason.$1, 'After that it may rain.');
    });

    test('rain after midnight counts for the evening before', () {
      final WeatherReport r = weather(
        change: rainWhen((DateTime t) => t.day == 7 && t.hour == 0),
        days: 3,
      );
      // 17:00 to 22:00 are dry, so the last hour of the day is still good.
      expect(advice(WeatherWork.spray, r, at: DateTime(2027, 1, 6, 17, 30)).fit, WorkFit.good);
    });

    test('wind now and calm later: wait, with the best hours', () {
      final WeatherReport r = weather(
        change: (HourForecast h) => h.at.hour < 16 ? hour(h.at, windKmh: 20) : h,
      );
      final WorkAdvice a = advice(WeatherWork.spray, r);
      expect(a.fit, WorkFit.wait);
      expect(a.best!.$2, <String, Object>{'from': '16:00', 'to': '18:00'});
      expect(a.reason.$1, 'The wind is too strong.');
    });

    test('a bad day names the next good one', () {
      final WeatherReport r = weather(
        change: (HourForecast h) => h.at.day < 8 ? hour(h.at, windKmh: 1) : h,
      );
      final WorkAdvice a = advice(WeatherWork.spray, r);
      expect(a.fit, WorkFit.wait);
      expect(a.best!.$1, 'Wait until {day}');
      expect(a.best!.$2['day'], DateTime(2027, 1, 8));
      expect(a.reason.$1, 'The air is too still. Spray can drift far.');
    });

    test('at night it is wait', () {
      expect(
        advice(WeatherWork.spray, weather(), at: DateTime(2027, 1, 6, 17, 59)).fit,
        WorkFit.good,
      );
      final WorkAdvice a = advice(WeatherWork.spray, weather(), at: DateTime(2027, 1, 6, 18));
      expect((a.fit, a.reason.$1), (WorkFit.wait, 'It is too dark now.'));
    });

    test('missing wind is never good', () {
      final WeatherReport r = weather(change: (HourForecast h) => hour(h.at, windKmh: null));
      expect(advice(WeatherWork.spray, r).fit, WorkFit.unknown);
    });
  });

  group('water', () {
    test('compares rain with the need, exactly at the limits', () {
      WorkFit rule(double rain) => WeatherAdvice.waterRule(rainMm: rain, needMm: 20);
      expect(rule(0), WorkFit.good);
      expect(rule(9.99), WorkFit.good);
      expect(rule(10), WorkFit.careful);
      expect(rule(19.99), WorkFit.careful);
      expect(rule(20), WorkFit.wait);
    });

    test('each crop needs its own share, and flooded rice more', () {
      expect(WeatherAdvice.cropWater.keys.toSet(), Crop.values.toSet());
      expect(WeatherAdvice.waterNeed(10, _farm(Crop.cassava)), closeTo(8, .001));
      expect(WeatherAdvice.waterNeed(10, _farm(Crop.rice)), closeTo(21, .001));
      // Rice on high land lives on rain.
      expect(WeatherAdvice.waterNeed(10, _farm(Crop.rice, land: LandKind.red)), closeTo(12, .001));
      expect(WeatherAdvice.waterNeed(10, null), 10);
    });

    test('the same rain is enough for cassava, but not for flooded rice', () {
      // ET0 is 15 mm in three days. Cassava needs 12, flooded rice 27.
      final WeatherReport r = weather(
        change: rainWhen((DateTime t) => t.day == 7 && t.hour >= 12 && t.hour < 16),
      );
      expect(advice(WeatherWork.water, r, farm: _farm(Crop.cassava)).fit, WorkFit.wait);
      expect(advice(WeatherWork.water, r, farm: _farm(Crop.rice)).fit, WorkFit.good);
    });

    test('very much rain tells rice farmers to let water out', () {
      final WeatherReport r = weather(
        change: rainWhen((DateTime t) => t.day == 7 && t.hour < 10, mm: 5),
      );
      final WorkAdvice a = advice(WeatherWork.water, r, farm: _farm(Crop.rice));
      expect(a.reason.$1, 'About {mm} mm of rain in 3 days. Be ready to let water out.');
    });

    test('rice stays dry for two weeks before the harvest', () {
      // Rice grows 110 days. On day 95 it still gets water, on day 96 not.
      WorkAdvice on(int day) => advice(
        WeatherWork.water,
        weather(),
        farm: _farm(Crop.rice, planted: WeatherReport.dayAfter(today, -day)),
      );
      expect(on(95).fit, WorkFit.good);
      expect(on(96).fit, WorkFit.wait);
      expect(on(96).reason.$1, 'The harvest is near. Keep the field dry.');
    });

    test('rain that already fell today does not count', () {
      final WeatherReport r = weather(
        change: rainWhen((DateTime t) => t.day == 6 && t.hour < 5, mm: 20),
      );
      expect(advice(WeatherWork.water, r).fit, WorkFit.good);
    });

    test('a day without ET0 is not known', () {
      final WeatherReport r = weather(
        day: (DayForecast d) =>
            d.date.day == 8 ? DayForecast(date: d.date, high: 30, rainMm: 0, hours: d.hours) : d,
      );
      expect(advice(WeatherWork.water, r).fit, WorkFit.unknown);
    });
  });

  group('fertilizer', () {
    test('the limits', () {
      expect(WeatherAdvice.fertilizerRule(4.99), WorkFit.good);
      expect(WeatherAdvice.fertilizerRule(5), WorkFit.careful);
      expect(WeatherAdvice.fertilizerRule(9.99), WorkFit.careful);
      expect(WeatherAdvice.fertilizerRule(10), WorkFit.wait);
    });

    test('only the next 24 hours count', () {
      WorkFit when(int day, int hour) => advice(
        WeatherWork.fertilizer,
        weather(change: rainWhen((DateTime t) => t.day == day && t.hour == hour, mm: 12)),
      ).fit;
      expect(when(7, 5), WorkFit.wait);
      expect(when(7, 6), WorkFit.good);
    });

    test('light rain right now waits for its end', () {
      final WorkAdvice a = advice(
        WeatherWork.fertilizer,
        weather(change: rainWhen((DateTime t) => t.day == 6 && t.hour == 6, mm: 1)),
      );
      expect((a.fit, a.reason.$1), (WorkFit.careful, 'It may rain now. Wait until it stops.'));
    });

    test('one missing hour is not known', () {
      final WeatherReport r = weather(
        change: (HourForecast h) => h.at.day == 7 && h.at.hour == 2 ? hour(h.at, rainMm: null) : h,
      );
      expect(advice(WeatherWork.fertilizer, r).fit, WorkFit.unknown);
    });
  });

  group('harvest and dry', () {
    test('the limits', () {
      expect(WeatherAdvice.dryRule(1), WorkFit.wait);
      expect(WeatherAdvice.dryRule(2), WorkFit.careful);
      expect(WeatherAdvice.dryRule(3), WorkFit.good);
    });

    WorkAdvice rainOn(int day, {DateTime? at}) => advice(
      WeatherWork.dry,
      weather(change: rainWhen((DateTime t) => t.day == day && t.hour == 14)),
      at: at,
    );

    test('dry days in a row, from today', () {
      expect(rainOn(9).fit, WorkFit.good);
      expect(rainOn(8).fit, WorkFit.careful);
      expect(rainOn(7).fit, WorkFit.wait);
      expect(rainOn(7).best!.$2['day'], DateTime(2027, 1, 8));
      expect(rainOn(7).reason.$2['day'], DateTime(2027, 1, 7));
    });

    test('rain of this morning is over in the evening', () {
      expect(rainOn(6).fit, WorkFit.wait);
      expect(rainOn(6, at: DateTime(2027, 1, 6, 15)).fit, WorkFit.good);
    });

    test('many small showers make a day wet from 1 mm', () {
      WorkFit drizzle(double mm) => advice(
        WeatherWork.dry,
        weather(change: rainWhen((DateTime t) => t.hour < 4, mm: mm, chance: 10)),
        day: DateTime(2027, 1, 8),
      ).fit;
      expect(drizzle(.24), WorkFit.good);
      expect(drizzle(.25), WorkFit.wait);
    });

    test('the end of the forecast is not known', () {
      final WorkAdvice a = advice(WeatherWork.dry, weather(days: 2));
      expect(a.fit, WorkFit.unknown);
    });
  });

  group('never good', () {
    test('with a forecast older than 24 hours', () {
      final DateTime loaded = DateTime(2027, 1, 6, 6, 30);
      final WeatherReport r = weather(loadedAt: loaded, days: 16);
      Set<WorkFit> fits(DateTime at) =>
          WeatherAdvice.forDay(r, at, at).map((WorkAdvice a) => a.fit).toSet();
      expect(fits(loaded.add(const Duration(hours: 24))), <WorkFit>{WorkFit.good});
      expect(fits(loaded.add(const Duration(hours: 24, minutes: 1))), <WorkFit>{WorkFit.unknown});
      // The clock of the phone was set back.
      expect(fits(loaded.subtract(const Duration(hours: 2))), <WorkFit>{WorkFit.unknown});
    });

    test('with no hours at all', () {
      final WeatherReport r = weather(day: (DayForecast d) => DayForecast(date: d.date));
      expect(WeatherAdvice.forDay(r, now, now).map((WorkAdvice a) => a.fit).toSet(), <WorkFit>{
        WorkFit.unknown,
      });
    });

    test('on a day that may still change', () {
      WorkFit on(int day) =>
          advice(WeatherWork.fertilizer, weather(), day: DateTime(2027, 1, day)).fit;
      expect(on(12), WorkFit.good);
      expect(on(13), WorkFit.careful);
    });
  });

  group('hints', () {
    List<HintKind> kinds(HourForecast Function(HourForecast h) change) =>
        WeatherAdvice.hints(weather(change: change), now).map((WeatherHint h) => h.kind).toList();
    HourForecast Function(HourForecast) at(int hourOfDay, HourForecast Function(DateTime t) make) =>
        (HourForecast h) => h.at.hour == hourOfDay ? make(h.at) : h;

    test('a quiet day has none', () => expect(kinds((HourForecast h) => h), isEmpty));

    test('heavy rain in one hour', () {
      expect(kinds(at(14, (DateTime t) => hour(t, rainChance: 90, rainMm: 14.9))), isEmpty);
      expect(kinds(at(14, (DateTime t) => hour(t, rainChance: 90, rainMm: 15))), <HintKind>[
        HintKind.heavyRain,
      ]);
    });

    test('heavy rain over the day', () {
      List<HintKind> five(double mm) =>
          kinds(rainWhen((DateTime t) => t.hour >= 12 && t.hour < 17, mm: mm));
      expect(five(6.9), isEmpty);
      expect(five(7), <HintKind>[HintKind.heavyRain]);
    });

    test('wind and gusts', () {
      expect(kinds(at(9, (DateTime t) => hour(t, windKmh: 38.9, gustKmh: 59.9))), isEmpty);
      expect(kinds(at(9, (DateTime t) => hour(t, windKmh: 39))), <HintKind>[HintKind.wind]);
      expect(kinds(at(9, (DateTime t) => hour(t, gustKmh: 60))), <HintKind>[HintKind.wind]);
    });

    test('thunder needs a real chance', () {
      expect(kinds(at(15, (DateTime t) => hour(t, code: 95, rainChance: 49))), isEmpty);
      expect(kinds(at(15, (DateTime t) => hour(t, code: 95, rainChance: 50))), <HintKind>[
        HintKind.storm,
      ]);
    });

    test('heat', () {
      expect(kinds(at(13, (DateTime t) => hour(t, feelsLike: 40.9))), isEmpty);
      expect(kinds(at(13, (DateTime t) => hour(t, feelsLike: 41))), <HintKind>[HintKind.heat]);
    });

    test('the title says the day when it is tomorrow', () {
      final WeatherHint h = WeatherAdvice.hints(
        weather(change: at(3, (DateTime t) => hour(t, gustKmh: 70))),
        now,
      ).single;
      expect(h.title(now).$1, 'Strong wind on {day} from {time}');
      expect(h.title(h.at).$1, 'Strong wind from {time}');
    });

    test('an old forecast has none', () {
      final WeatherReport r = weather(
        change: at(14, (DateTime t) => hour(t, gustKmh: 90)),
        loadedAt: now.subtract(const Duration(hours: 25)),
      );
      expect(WeatherAdvice.hints(r, now), isEmpty);
    });
  });

  group('wetter or drier', () {
    RainOutlook rule(double usual, double change) =>
        WeatherAdvice.outlook(usual: usual, change: change);

    test('small weeks need 5 mm', () {
      expect(rule(5, 4.99), RainOutlook.normal);
      expect(rule(5, 5), RainOutlook.wetter);
      expect(rule(9, -5), RainOutlook.drier);
      expect(rule(9, -4.99), RainOutlook.normal);
    });

    test('rainy weeks need 30 in 100', () {
      expect(rule(100, 29.9), RainOutlook.normal);
      expect(rule(100, 30), RainOutlook.wetter);
      expect(rule(100, -30), RainOutlook.drier);
    });

    test('a missing number is not known', () {
      expect(WeatherAdvice.outlook(usual: null, change: 3), RainOutlook.unknown);
      expect(WeatherAdvice.outlook(usual: 3, change: null), RainOutlook.unknown);
    });
  });

  test('a rainy day', () {
    bool rainy(int? chance, double mm) =>
        WeatherAdvice.isRainyDay(DayForecast(date: today, rainChance: chance, rainMm: mm));
    expect(rainy(49, 4.9), isFalse);
    expect(rainy(50, .9), isFalse);
    expect(rainy(50, 1), isTrue);
    expect(rainy(10, 5), isTrue);
    expect(rainy(null, 1), isTrue);
  });
}
