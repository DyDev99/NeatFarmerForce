import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';

/// Today's weather at one farm: rain, heat, and when to spray. Shows nothing
/// until a forecast of the last day is there.
class FarmWeather extends StatelessWidget {
  const FarmWeather({required this.place, super.key});

  /// Null for a farm without a place. It then shows the weather at home.
  final MapPoint? place;

  @override
  Widget build(BuildContext context) {
    final DateTime now = AppClock.cambodia();
    final WeatherReport? report = context.watch<WeatherCubit>().state.at(place);
    if (report == null || report.isOld(now)) {
      return const SizedBox();
    }
    final Words short = report.short(now);
    final WorkAdvice spray = WeatherAdvice.sprayToday(report, now);
    final bool rain = report.nextRain(now) != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: context.colors.surfaceMuted,
        borderRadius: context.shape.control,
      ),
      child: Row(
        spacing: 14,
        children: <Widget>[
          Icon(
            rain ? Icons.water_drop_outlined : AppIcons.sun,
            size: 32,
            color: context.tone(rain ? AppTone.info : AppTone.warning).solid,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr(place == null ? 'Weather near you' : 'Weather at this farm'),
                  style: context.text.bodyMedium,
                ),
                Text(context.words(short), style: context.text.titleMedium),
                Text(
                  '${context.tr('Spray')}: ${context.tr(spray.fit.label)}. ${context.words(spray.best ?? spray.reason)}',
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          Text(WeatherWords.degrees(report.hourOf(now)?.degrees), style: context.text.titleLarge),
        ],
      ),
    );
  }
}
