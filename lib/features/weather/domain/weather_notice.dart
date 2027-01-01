import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/localization/app_language.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

/// One message about the weather, for a time on a clock in Cambodia.
class WeatherNotice extends Equatable {
  const WeatherNotice({required this.at, required this.hint, this.farm});

  final DateTime at;
  final WeatherHint hint;

  /// Null speaks of the weather at home.
  final Farm? farm;

  /// Never from 20:00 to 5:00.
  static const int firstHour = 5;
  static const int lastHour = 20;

  /// The next time for a message after [now]. [shown] is when the last one
  /// came: no day gets a second one, also when the farmer chooses another
  /// time.
  static DateTime nextTime(ReminderTime time, DateTime now, DateTime? shown) {
    final DateTime today = DateTime(now.year, now.month, now.day, time.hour);
    return today.isAfter(now) && !(shown?.isSameDay(now) ?? false)
        ? today
        : DateTime(now.year, now.month, now.day + 1, time.hour);
  }

  /// The one message to plan, or null when nothing bad is coming. Looks at the
  /// 24 hours after the message, and takes the worst thing of all farms.
  static WeatherNotice? plan({
    required AppSettings settings,
    required List<(Farm?, WeatherReport)> reports,
    required DateTime now,
    DateTime? shown,
  }) {
    if (!settings.reminders.contains(ReminderKind.weather)) {
      return null;
    }
    final DateTime at = nextTime(settings.reminderTime, now, shown);
    assert(at.hour >= firstHour && at.hour < lastHour);
    WeatherNotice? worst;
    for (final (Farm? farm, WeatherReport report) in reports) {
      final WeatherHint? hint = WeatherAdvice.hints(report, at).firstOrNull;
      if (hint != null && (worst == null || hint.kind.index < worst.hint.kind.index)) {
        worst = WeatherNotice(at: at, hint: hint, farm: farm);
      }
    }
    return worst;
  }

  @override
  List<Object?> get props => <Object?>[at, hint, farm?.id];
}

/// The notifications of the phone.
abstract interface class NoticeSender {
  /// Shows [title] and [text] at [at], on a clock in Cambodia.
  Future<void> plan(
    DateTime at, {
    required AppLanguage language,
    required String title,
    required String text,
  });

  /// Takes back the one that was planned for [at].
  Future<void> cancel(DateTime at);

  /// May the app show notifications?
  Future<bool> isAllowed();

  /// Asks the farmer, as far as the phone lets the app ask.
  Future<bool> ask();
}
