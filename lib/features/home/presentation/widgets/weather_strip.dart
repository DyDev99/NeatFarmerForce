import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/sync/presentation/sync_words.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';

/// The weather of today in one line. Opens the weather tab.
class WeatherStrip extends StatelessWidget {
  const WeatherStrip({required this.onTap, super.key});

  final VoidCallback onTap;

  static Words? _old(BuildContext context, WeatherReport? saved, DateTime now) => saved == null
      ? null
      : (
          'Old weather, from {time}',
          <String, Object>{'time': context.whenWords(saved.loadedAt, now)},
        );

  @override
  Widget build(BuildContext context) {
    final WeatherState weather = context.watch<WeatherCubit>().state;
    final DateTime now = AppClock.cambodia();
    final WeatherReport? saved = weather.report;
    final WeatherReport? report = (saved?.isOld(now) ?? true) ? null : saved;
    final Words line =
        report?.short(now) ??
        _old(context, saved, now) ??
        (
          weather.needsPlace
              ? 'Choose your place to see the weather'
              : weather.status == LoadStatus.failed
              ? 'No weather now. Tap to try again.'
              : 'Loading the weather',
          const <String, Object>{},
        );
    final bool dark = context.theme.brightness == Brightness.dark;
    final Color fill = dark ? context.colors.surfaceMuted : context.scheme.primary;
    final Color ink = dark ? context.scheme.onSurface : context.scheme.onPrimary;
    return Material(
      color: fill,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              spacing: AppSpacing.sm,
              children: <Widget>[
                Icon(
                  report?.nextRain(now) == null ? Icons.wb_sunny : Icons.water_drop,
                  color: context.colors.accent,
                  size: 26,
                ),
                Expanded(
                  child: Text(
                    context.tr(line.$1, line.$2),
                    style: context.text.bodyMedium!.copyWith(color: ink),
                  ),
                ),
                if (report != null)
                  Text(
                    WeatherWords.degrees(report.hourOf(now)?.degrees),
                    style: context.text.titleLarge!.copyWith(color: ink),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
