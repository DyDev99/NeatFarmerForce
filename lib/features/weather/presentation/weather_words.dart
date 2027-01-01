import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/sync/presentation/sync_words.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';
import 'package:url_launcher/url_launcher.dart';

extension WorkFitLook on WorkFit {
  AppTone get tone => switch (this) {
    WorkFit.good => AppTone.success,
    WorkFit.careful => AppTone.warning,
    WorkFit.wait => AppTone.danger,
    WorkFit.unknown => AppTone.neutral,
  };

  IconData get icon => switch (this) {
    WorkFit.good => AppIcons.check,
    WorkFit.careful => AppIcons.warning,
    WorkFit.wait => AppIcons.time,
    WorkFit.unknown => AppIcons.help,
  };
}

extension RainOutlookLook on RainOutlook {
  IconData get icon => switch (this) {
    RainOutlook.wetter => AppIcons.waterDrop,
    RainOutlook.normal => AppIcons.flat,
    RainOutlook.drier => AppIcons.sun,
    RainOutlook.unknown => AppIcons.help,
  };

  /// For a narrow place.
  String get short => switch (this) {
    RainOutlook.wetter => 'Wetter',
    RainOutlook.normal => 'As usual',
    RainOutlook.drier => 'Drier',
    RainOutlook.unknown => '?',
  };
}

extension WeatherWords on BuildContext {
  /// The weather where [farm] is, or at home when nobody knows its place.
  WeatherReport? weatherOf(Farm? farm) {
    final WeatherState state = watch<WeatherCubit>().state;
    return state.at(farm?.place);
  }

  /// The advice for [farm], with the planting day that its diary tells.
  List<WorkAdvice> adviceFor(WeatherReport report, DateTime day, Farm? farm) =>
      WeatherAdvice.forDay(
        report,
        day,
        AppClock.cambodia(),
        farm: farm == null ? null : careOf(farm).farm,
      );

  /// `Updated today 6:10`, `Updated yesterday 16:00`
  String updatedWords(WeatherReport report) {
    final DateTime now = AppClock.cambodia();
    final String when = whenWords(report.loadedAt, now);
    return tr(
      report.loadedAt.isSameDay(now) ? 'Updated today {time}' : 'Updated {time}',
      <String, Object>{'time': when},
    );
  }

  /// `Canal field. Updated today 6:10`
  String placeAndTime(Farm? farm, WeatherReport report) =>
      <String>[if (farm != null) farm.title(this), updatedWords(report)].join('. ');

  /// `33°`, or a line when the service did not say.
  static String degrees(double? value) => value == null ? '–' : '${value.round()}°';
  static String percent(num? value) => value == null ? '–' : '${value.round()}%';
  static String mm(double? value) => value == null
      ? '–'
      : value > 0 && value < 1
      ? '<1 mm'
      : '${value.round()} mm';
  static String kmh(double? value) => value == null ? '–' : '${value.round()} km/h';
  static String time(DateTime? t) =>
      t == null ? '–' : '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

  /// `70%, 8 mm`. The millimetres only when rain is likely.
  static String rain(DayForecast d) => WeatherAdvice.isRainyDay(d)
      ? '${percent(d.rainChance)}, ${mm(d.rainMm)}'
      : percent(d.rainChance);

  /// Opens the phone or the browser. Shows [instead] when there is none.
  Future<void> openOutside(Uri address, String instead) async {
    bool opened = false;
    try {
      opened = await launchUrl(address, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
    if (!opened && mounted) {
      AppToast.show(this, instead);
    }
  }
}
