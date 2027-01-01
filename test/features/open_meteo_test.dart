import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/core/utilities/load_status.dart';
import 'package:nff_farmer_app/features/weather/data/open_meteo_weather_repository.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_month.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';

/// Real answers for Phnom Penh of 1 January 2027. `missing` has holes in it.
String _file(String name) => File('test/fixtures/open_meteo_$name.json').readAsStringSync();

void main() {
  /// The answers were given at 11:12 in Cambodia.
  final DateTime moment = DateTime.utc(2027, 1, 1, 4, 12);
  final DateTime loaded = AppClock.inCambodia(moment);
  WeatherReport read(String name, {String? outlook}) => OpenMeteoWeatherRepository.parse(
    jsonDecode(_file(name)),
    outlook: outlook == null ? null : jsonDecode(_file(outlook)),
    loadedAt: loaded,
  );

  group('a real answer', () {
    test('has the last week, today and 15 more days', () {
      final WeatherReport r = read('forecast');
      expect(r.days, hasLength(23));
      expect(r.next(loaded, 16), hasLength(16));
      final DayForecast today = r.dayOf(loaded)!;
      expect(today.date, DateTime(2027));
      expect(today.hours, hasLength(24));
      expect(today.sunrise!.hour, 6);
      expect(today.uv, greaterThan(0));
      expect(r.rainLastWeek(loaded), closeTo(.4, .001));
    });

    test('rain and gusts belong to the hour before their time', () {
      final Map<String, Object?> json = jsonDecode(_file('forecast')) as Map<String, Object?>;
      final Map<String, Object?> hourly = json['hourly']! as Map<String, Object?>;
      final int i = (hourly['time']! as List<Object?>).indexOf('2027-01-01T14:00');
      final HourForecast h = OpenMeteoWeatherRepository.parse(
        json,
        loadedAt: loaded,
      ).hourOf(DateTime(2027, 1, 1, 14))!;
      double value(String name, int at) =>
          ((hourly[name]! as List<Object?>)[at]! as num).toDouble();
      expect(h.degrees, value('temperature_2m', i));
      expect(h.windKmh, value('wind_speed_10m', i));
      expect(h.gustKmh, value('wind_gusts_10m', i + 1));
      expect(h.et0Mm, value('et0_fao_evapotranspiration', i + 1));
      expect(h.rainChance, value('precipitation_probability', i + 1));
    });

    test('gives advice for every day of the first week', () {
      final WeatherReport r = read('forecast');
      for (int i = 0; i < 7; i++) {
        final DateTime day = WeatherReport.dayAfter(loaded, i);
        for (final WorkAdvice a in WeatherAdvice.forDay(r, day, loaded)) {
          expect(a.fit, isNot(WorkFit.unknown), reason: '${a.work.name} in $i days');
        }
      }
    });

    test('the outlook is read by week, and weeks without numbers are not known', () {
      final WeatherReport r = read('forecast', outlook: 'outlook');
      expect(r.weeks.values.toSet(), contains(RainOutlook.unknown));
      for (final MonthDay d in WeatherMonth.of(r, loaded).skip(16)) {
        expect(d.forecast, isNull);
        expect(d.outlook, isNot(RainOutlook.unknown), reason: '${d.date}');
      }
    });
  });

  group('an answer with holes', () {
    test('keeps what is there and never says good without numbers', () {
      final WeatherReport r = read('missing');
      final DayForecast today = r.dayOf(loaded)!;
      expect((today.uv, today.sunrise), (null, null));
      expect(r.hourOf(loaded)!.windKmh, isNull);
      expect(r.hourOf(loaded)!.code, isNull);
      expect(r.dayOf(DateTime(2027, 1, 2))!.isKnown, isFalse);
      expect(r.dayOf(DateTime(2027, 1, 3))!.isKnown, isFalse);
      for (final WorkAdvice a in WeatherAdvice.forDay(r, loaded, loaded)) {
        expect(a.fit, isNot(WorkFit.good), reason: a.work.name);
      }
      expect(WeatherMonth.summary(r, loaded).single.$1, 'We do not know all of the next 7 days.');
    });

    test('an answer without days, or without anything, is refused', () {
      expect(() => read('empty'), throwsFormatException);
      for (final Object? json in <Object?>[null, <String, Object?>{}]) {
        expect(
          () => OpenMeteoWeatherRepository.parse(json, loadedAt: loaded),
          throwsFormatException,
        );
      }
    });
  });

  group('time in Cambodia', () {
    test('a day starts at 17:00 UTC', () {
      expect(AppClock.inCambodia(DateTime.utc(2027, 1, 31, 16, 59)), DateTime(2027, 1, 31, 23, 59));
      expect(AppClock.inCambodia(DateTime.utc(2027, 1, 31, 17)), DateTime(2027, 2));
      expect(AppClock.momentOf(DateTime(2027, 2)), DateTime.utc(2027, 1, 31, 17));
    });

    test('today changes at midnight, also into another month', () {
      final WeatherReport r = read('forecast');
      final DateTime before = AppClock.inCambodia(DateTime.utc(2027, 1, 1, 16, 59));
      final DateTime after = AppClock.inCambodia(DateTime.utc(2027, 1, 1, 17));
      expect(r.dayOf(before)!.date, DateTime(2027));
      expect(r.dayOf(after)!.date, DateTime(2027, 1, 2));
      expect(r.hoursFrom(before, 3).map((HourForecast h) => h.at), <DateTime>[
        DateTime(2027, 1, 1, 23),
        DateTime(2027, 1, 2),
        DateTime(2027, 1, 2, 1),
      ]);
      // The last day of the year is the day before.
      expect(r.dayOf(WeatherReport.dayAfter(before, -1))!.date, DateTime(2026, 12, 31));
    });
  });

  group('asking the service', () {
    late AppDatabase db;
    late List<Uri> asked;
    late DateTime now;
    int status = 200;
    int monthStatus = 200;
    String forecast = '';

    WeatherCubit cubit() => WeatherCubit(
      OpenMeteoWeatherRepository(
        db.settingsDao,
        db.weatherDao,
        now: () => now,
        client: MockClient((http.Request r) async {
          asked.add(r.url);
          final bool month = r.url.host.startsWith('seasonal');
          return http.Response.bytes(
            utf8.encode(month ? _file('outlook') : forecast),
            month ? monthStatus : status,
          );
        }),
      ),
      now: () => AppClock.inCambodia(now),
    );
    Iterable<Uri> to(String host) => asked.where((Uri u) => u.host == host);
    Iterable<Uri> days() => to('api.open-meteo.com');
    Iterable<Uri> months() => to('seasonal-api.open-meteo.com');

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      asked = <Uri>[];
      now = moment;
      status = 200;
      monthStatus = 200;
      forecast = _file('forecast');
    });
    tearDown(() => db.close());

    const MapPoint home = MapPoint(11.55123, 104.92456);

    test('sends the place with two decimals, and the right names', () async {
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home, MapPoint(11.5499, 104.9211), MapPoint(11, 105)]);
      expect(days(), hasLength(2));
      final Map<String, String> q = days().first.queryParameters;
      expect((q['latitude'], q['longitude']), ('11.55', '104.92'));
      expect((q['forecast_days'], q['timezone']), ('16', 'Asia/Phnom_Penh'));
      // Every name that we ask for stands in the real answer.
      final Map<String, Object?> real = jsonDecode(forecast) as Map<String, Object?>;
      for (final String part in <String>['hourly', 'daily']) {
        expect((real[part]! as Map<String, Object?>).keys, containsAll(q[part]!.split(',')));
      }
      expect(
        ((jsonDecode(_file('outlook')) as Map<String, Object?>)['weekly']! as Map<String, Object?>)
            .keys,
        containsAll(months().first.queryParameters['weekly']!.split(',')),
      );
      expect(asked.toString(), isNot(contains('55123')));
      expect(c.state.report!.weeks, isNotEmpty);
      await c.close();
    });

    test('asks at most every three hours, also after a restart', () async {
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home]);
      now = moment.add(const Duration(hours: 2, minutes: 59));
      await c.load();
      await cubit().show(const <MapPoint>[home]);
      expect(days(), hasLength(1));
      now = moment.add(const Duration(hours: 3));
      await c.load();
      expect(days(), hasLength(2));
      await c.close();
    });

    test('asks for the month once a day', () async {
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home]);
      now = moment.add(const Duration(hours: 23, minutes: 59));
      await c.load();
      expect((days().length, months().length), (2, 1));
      // The saved outlook is still there.
      expect(c.state.report!.weeks, isNotEmpty);
      now = now.add(const Duration(hours: 3));
      await c.load();
      expect((days().length, months().length), (3, 2));
      await c.close();
    });

    test('without the month the forecast still shows', () async {
      monthStatus = 500;
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home]);
      expect(c.state.status, LoadStatus.ready);
      expect(c.state.report!.outlookOf(DateTime(2027, 1, 20)), RainOutlook.unknown);
      await c.close();
    });

    test('without internet the last weather shows, with its age', () async {
      await cubit().show(const <MapPoint>[home]);
      status = 503;
      now = moment.add(const Duration(hours: 30));
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home]);
      expect(c.state.status, LoadStatus.failed);
      expect(c.state.report!.loadedAt, loaded);
      expect(c.state.report!.isOld(AppClock.inCambodia(now)), isTrue);
      await c.close();
    });

    test('an answer that cannot be read does not replace the saved one', () async {
      await cubit().show(const <MapPoint>[home]);
      forecast = _file('empty');
      now = moment.add(const Duration(hours: 4));
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home]);
      expect((c.state.status, c.state.report!.days.length), (LoadStatus.failed, 23));
      await c.close();
    });

    test('a refused question can be tried again', () async {
      status = 429;
      final WeatherCubit c = cubit();
      await c.show(const <MapPoint>[home]);
      expect((c.state.status, c.state.report), (LoadStatus.failed, null));
      status = 200;
      await c.load();
      expect(c.state.status, LoadStatus.ready);
      await c.close();
    });

    test('without a place it asks the farmer, and remembers the answer', () async {
      final WeatherCubit first = cubit();
      await first.show(const <MapPoint>[]);
      expect(first.state.needsPlace, isTrue);
      expect(asked, isEmpty);
      await first.choosePlace(home);
      expect((first.state.needsPlace, first.state.status), (false, LoadStatus.ready));
      await first.close();

      final WeatherCubit next = cubit();
      await next.show(const <MapPoint>[]);
      expect(next.state.report, isNotNull);
      await next.close();
    });
  });
}
