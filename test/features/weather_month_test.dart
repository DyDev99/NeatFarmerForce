import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_month.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

import '../support/weather.dart';

void main() {
  final DateTime now = weatherNow;

  test('today and 30 more days, in three levels', () {
    final List<MonthDay> days = WeatherMonth.of(weather(), now);
    expect(days, hasLength(31));
    expect((days.first.date, days.last.date), (DateTime(2027, 1, 6), DateTime(2027, 2, 5)));
    expect(days.take(7).every((MonthDay d) => d.level == DayLevel.forecast), isTrue);
    expect(days.skip(7).take(9).every((MonthDay d) => d.level == DayLevel.mayChange), isTrue);
    expect(days.skip(16).every((MonthDay d) => d.level == DayLevel.outlook), isTrue);
  });

  test('far days have no numbers, even when a service sent them', () {
    final List<MonthDay> days = WeatherMonth.of(
      weather(days: 31, change: rainWhen((_) => true)),
      now,
    );
    expect(days.skip(16).every((MonthDay d) => d.forecast == null), isTrue);
  });

  test('a day that the service left out becomes an outlook', () {
    final MonthDay d = WeatherMonth.of(weather(days: 10), now)[12];
    expect((d.level, d.outlook), (DayLevel.outlook, RainOutlook.unknown));
  });

  test('each far day finds its week, also in the next month', () {
    final List<MonthDay> days = WeatherMonth.of(
      weather(
        weeks: <DateTime, RainOutlook>{
          DateTime(2027, 1, 18): RainOutlook.drier,
          DateTime(2027, 2): RainOutlook.wetter,
        },
      ),
      now,
    );
    RainOutlook? on(DateTime date) => days.singleWhere((MonthDay d) => d.date == date).outlook;
    expect(on(DateTime(2027, 1, 24)), RainOutlook.drier);
    expect(on(DateTime(2027, 1, 25)), RainOutlook.unknown);
    expect(on(DateTime(2027, 2)), RainOutlook.wetter);
  });

  group('the first line', () {
    List<Words> line(bool Function(DateTime t) wet) =>
        WeatherMonth.summary(weather(change: rainWhen(wet)), now);

    test('counts rainy days and names the first dry one', () {
      final List<Words> l = line((DateTime t) => t.hour == 14 && <int>{6, 7, 9}.contains(t.day));
      expect(l.first.$1, 'Next 7 days: rain on {n} days.');
      expect(l.first.$2, <String, Object>{'n': 3});
      expect(l.last.$2, <String, Object>{'day': DateTime(2027, 1, 8)});
    });

    test('no rain, one day, every day', () {
      expect(line((_) => false).single.$1, 'Next 7 days: no rain expected.');
      expect(
        line((DateTime t) => t.day == 8 && t.hour == 3).first.$1,
        'Next 7 days: rain on 1 day.',
      );
      expect(line((DateTime t) => t.hour == 3).single.$1, 'Next 7 days: rain every day.');
    });
  });

  group('farm jobs', () {
    Farm corn(int day) => Farm(
      id: 'a',
      name: 'a',
      crop: Crop.corn,
      land: LandKind.red,
      hectares: 1,
      plantedOn: WeatherReport.dayAfter(now, -day),
    );
    Map<FarmEventKind, DateTime> events(Farm f, [List<WorkRecord> diary = const <WorkRecord>[]]) =>
        <FarmEventKind, DateTime>{
          for (final FarmEvent e in FarmCare.of(f, diary, now).events) e.kind: e.day,
        };

    test('planting, the next fertilizer and the harvest', () {
      // Corn grows 100 days and gets fertilizer every 30.
      final Map<FarmEventKind, DateTime> e = events(corn(20));
      expect(e[FarmEventKind.planting], DateTime(2026, 12, 17));
      expect(e[FarmEventKind.feed], DateTime(2027, 1, 16));
      expect(e[FarmEventKind.harvest], DateTime(2027, 3, 27));
    });

    test('what is late stands on today', () {
      expect(events(corn(40))[FarmEventKind.feed], DateTime(2027, 1, 6));
      expect(events(corn(120))[FarmEventKind.harvest], DateTime(2027, 1, 6));
    });

    test('the end of the season needs no fertilizer', () {
      expect(events(corn(75)).keys, isNot(contains(FarmEventKind.feed)));
    });

    test('work that is written down moves the next fertilizer', () {
      final WorkRecord fed = WorkRecord(
        id: 'r',
        farmId: 'a',
        kind: WorkKind.feed,
        amount: 1,
        at: DateTime(2027, 1, 5, 17),
      );
      expect(events(corn(20), <WorkRecord>[fed])[FarmEventKind.feed], DateTime(2027, 2, 4));
    });
  });
}
