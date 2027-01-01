import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/data/mock_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/settings/data/mock_settings_repository.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/weather/data/phone_notices.dart';
import 'package:nff_farmer_app/features/weather/data/weather_notices.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_notice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

import '../support/weather.dart';

void main() {
  /// Rain of 60 mm each afternoon.
  WeatherReport stormy({DateTime? loadedAt}) => weather(
    loadedAt: loadedAt,
    change: rainWhen((DateTime t) => t.hour >= 14 && t.hour < 18, mm: 15),
  );

  test('every time to choose lies between 5:00 and 20:00', () {
    for (final ReminderTime t in ReminderTime.values) {
      expect(t.hour, inInclusiveRange(WeatherNotice.firstHour, WeatherNotice.lastHour - 1));
    }
  });

  group('the time', () {
    DateTime next(ReminderTime t, int hour, {DateTime? shown, int minute = 0}) =>
        WeatherNotice.nextTime(t, DateTime(2027, 1, 31, hour, minute), shown);

    test('today if it is still to come, or else tomorrow', () {
      expect(next(ReminderTime.early, 5, minute: 59), DateTime(2027, 1, 31, 6));
      expect(next(ReminderTime.early, 6), DateTime(2027, 2, 1, 6));
    });

    test('never twice on one day', () {
      expect(
        next(ReminderTime.evening, 9, shown: DateTime(2027, 1, 31, 6)),
        DateTime(2027, 2, 1, 18),
      );
      expect(
        next(ReminderTime.evening, 9, shown: DateTime(2027, 1, 30, 18)),
        DateTime(2027, 1, 31, 18),
      );
    });
  });

  group('planning', () {
    late AppDatabase db;
    late MockNotices phone;
    late MockSettingsRepository settings;
    late FakeWeather service;
    late DateTime now;
    late WeatherNotices notices;

    setUp(() {
      AppClock.stopAt(weatherNow);
      db = AppDatabase(NativeDatabase.memory());
      phone = MockNotices();
      settings = MockSettingsRepository();
      service = FakeWeather(kept: stormy());
      now = weatherNow;
      notices = WeatherNotices(
        notes: db.settingsDao,
        settings: settings,
        farms: MockFarmsRepository(latency: Duration.zero),
        weather: service,
        sender: phone,
        now: () => now,
      );
    });
    tearDown(() async {
      AppClock.stopAt(null);
      await db.close();
    });

    test('one message for the next morning, however often the weather comes', () async {
      await notices.plan();
      await notices.plan();
      expect(phone.planned.keys, <DateTime>[DateTime(2027, 1, 7, 6)]);
      final (String title, String text) = phone.planned.values.single;
      expect(title, 'Canal field: Heavy rain from 14:00');
      expect(text, contains('60 mm'));
      expect(text, contains('not an official warning'));
    });

    test('another time moves it, and off takes it back', () async {
      await notices.plan();
      await settings.save(const AppSettings(reminderTime: ReminderTime.noon));
      await notices.plan();
      expect(phone.planned.keys, <DateTime>[DateTime(2027, 1, 6, 12)]);
      await settings.save(const AppSettings(reminders: <ReminderKind>{}));
      await notices.plan();
      expect(phone.planned, isEmpty);
    });

    test('after a message came, the day gets no second one', () async {
      now = DateTime(2027, 1, 6, 5);
      service.kept = stormy(loadedAt: now);
      await notices.plan();
      expect(phone.planned.keys, <DateTime>[DateTime(2027, 1, 6, 6)]);
      now = DateTime(2027, 1, 6, 7);
      await notices.plan();
      await settings.save(const AppSettings(reminderTime: ReminderTime.evening));
      await notices.plan();
      // The message of 6:00 stays on the screen. Tomorrow evening is too far
      // away for this forecast.
      expect(phone.planned.keys, <DateTime>[DateTime(2027, 1, 6, 6)]);
      now = DateTime(2027, 1, 6, 19);
      service.kept = stormy(loadedAt: now);
      await notices.plan();
      expect(phone.planned.keys, <DateTime>[DateTime(2027, 1, 6, 6), DateTime(2027, 1, 7, 18)]);
    });

    test('quiet weather, or an old forecast, plans nothing', () async {
      service.kept = weather();
      await notices.plan();
      expect(phone.planned, isEmpty);
      service.kept = stormy(loadedAt: now.subtract(const Duration(hours: 1)));
      await notices.plan();
      // At 6:00 tomorrow it is 24 and a half hours old.
      expect(phone.planned, isEmpty);
    });

    test('it speaks the language of the farmer', () async {
      await settings.save(const AppSettings(language: AppLanguage.khmer));
      await notices.plan();
      expect(phone.planned.values.single.$1, contains('ភ្លៀងខ្លាំង'));
    });

    test('in the background it asks only for weather that is not fresh', () async {
      await notices.refresh();
      expect(service.asked, 0);
      now = weatherNow.add(const Duration(hours: 3));
      service.answer = stormy(loadedAt: now);
      await notices.refresh();
      // The three sample farms have places of their own.
      expect(service.asked, 3);
    });

    test('a farmer without farms hears about the village', () async {
      final WeatherNotices village = WeatherNotices(
        notes: db.settingsDao,
        settings: settings,
        farms: MockFarmsRepository(seed: <Farm>[], latency: Duration.zero),
        weather: service,
        sender: phone,
        now: () => now,
      );
      await village.plan();
      expect(phone.planned, isEmpty);
      await village.plan(home: const MapPoint(11, 105));
      expect(phone.planned.values.single.$1, 'Heavy rain from 14:00');
    });
  });
}
