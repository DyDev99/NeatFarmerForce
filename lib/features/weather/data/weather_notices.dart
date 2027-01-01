import 'package:flutter/foundation.dart';

import 'package:nff_farmer_app/core/localization/app_language.dart';
import 'package:nff_farmer_app/core/localization/date_words.dart';
import 'package:nff_farmer_app/core/localization/language_scope.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_notice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// Keeps the one weather message of the next day up to date: while the app is
/// open after every forecast, and now and then in the background.
class WeatherNotices {
  WeatherNotices({
    required this._notes,
    required this._settings,
    required this._farms,
    required this._weather,
    required this._sender,
    DateTime Function()? now,
  }) : _now = now ?? AppClock.cambodia;

  static const String _home = 'weather.home';
  static const String _next = 'weather.noticeNext';
  static const String _shown = 'weather.noticeShown';

  final SettingsDao _notes;
  final SettingsRepository _settings;
  final FarmsRepository _farms;
  final WeatherRepository _weather;
  final NoticeSender _sender;
  final DateTime Function() _now;
  Future<void> _work = Future<void>.value();

  /// Plans the next message from the saved weather. One at a time, so that two
  /// forecasts do not plan two messages.
  Future<void> plan({MapPoint? home, AppSettings? settings}) => _work = _work.then((_) async {
    try {
      if (home != null) {
        await _notes.writeAll(<String, String>{_home: '${home.latitude},${home.longitude}'});
      }
      await _plan(settings ?? await _settings.load());
    } on Object catch (e) {
      // The app works without messages.
      debugPrint('Weather message: ${e.runtimeType}');
    }
  });

  /// Without a page: gets weather that is no longer fresh, then plans.
  Future<void> refresh() async {
    for (final MapPoint place in (await _places()).values.toSet()) {
      try {
        if (!((await _weather.saved(place))?.isFresh(_now()) ?? false)) {
          await _weather.load(place);
        }
      } on Object catch (e) {
        debugPrint('Weather in the background: ${e.runtimeType}');
        break;
      }
    }
    await plan();
  }

  /// Every farm with a place, and the home under null.
  Future<Map<Farm?, MapPoint>> _places() async {
    final List<double?> home = (await _notes.read(_home) ?? '')
        .split(',')
        .map(double.tryParse)
        .toList();
    return <Farm?, MapPoint>{
      for (final Farm f in await _farms.watchAll().first) f: ?f.place,
      if (home case [final double latitude, final double longitude])
        null: MapPoint(latitude, longitude),
    };
  }

  Future<void> _plan(AppSettings settings) async {
    final DateTime now = _now();
    final DateTime? next = DateTime.tryParse(await _notes.read(_next) ?? '');
    DateTime? shown = DateTime.tryParse(await _notes.read(_shown) ?? '');
    if (next != null) {
      if (next.isAfter(now)) {
        await _sender.cancel(next);
      } else {
        shown = next;
        await _notes.writeAll(<String, String>{_shown: next.toIso8601String()});
      }
    }
    final WeatherNotice? notice = WeatherNotice.plan(
      settings: settings,
      now: now,
      shown: shown,
      reports: <(Farm?, WeatherReport)>[
        for (final MapEntry<Farm?, MapPoint> e in (await _places()).entries)
          if (await _weather.saved(e.value) case final WeatherReport report) (e.key, report),
      ],
    );
    if (notice == null) {
      await _notes.forget(<String>[_next]);
      return;
    }
    final AppLanguage language = settings.language;
    final String title = translateWords(language, notice.hint.title(notice.at));
    await _sender.plan(
      notice.at,
      language: language,
      title: notice.farm == null ? title : '${translate(language, notice.farm!.name)}: $title',
      text:
          '${translateWords(language, notice.hint.text)} '
          '${translate(language, 'A hint from the forecast, not an official warning.')}',
    );
    await _notes.writeAll(<String, String>{_next: notice.at.toIso8601String()});
  }
}
