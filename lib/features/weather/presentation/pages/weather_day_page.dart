import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_month.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/farm_jobs.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/old_forecast.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/work_rows.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// One day: when it rains, what work fits, and what the farm needs.
class WeatherDayPage extends StatelessWidget {
  const WeatherDayPage({required this.farmId, required this.day, super.key});

  final String? farmId;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final Farm? farm = context.select((FarmsCubit c) => c.state.byId(farmId));
    final WeatherReport? report = context.weatherOf(farm);
    final DateTime now = AppClock.cambodia();
    final MonthDay? known = report == null
        ? null
        : WeatherMonth.of(report, now).where((MonthDay d) => d.date.isSameDay(day)).firstOrNull;
    final DayForecast? forecast = known?.forecast;
    final List<FarmEvent> jobs = <FarmEvent>[
      if (farm != null)
        for (final FarmEvent e in context.careOf(farm).events)
          if (e.day.isSameDay(day)) e,
    ];
    return AppPage(
      title: context.longDate(day),
      subtitle: report == null ? null : context.placeAndTime(farm, report),
      bodyGap: AppSpacing.md,
      children: <Widget>[
        if (report?.isOld(now) ?? false) OldForecast(farm: farm),
        if (forecast == null)
          NoteBox(
            quiet: true,
            title: context.tr(known?.outlook?.label ?? RainOutlook.unknown.label),
            text: context.tr('This day is too far away to know more.'),
          )
        else ...<Widget>[
          _Headline(day: forecast),
          if (known!.level == DayLevel.mayChange)
            NoteBox(
              quiet: true,
              title: context.tr(DayLevel.mayChange.label),
              text: context.tr('Days far away can change. Check again each morning.'),
            ),
          _Parts(day: forecast),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: <Widget>[
              Text(context.tr('What fits on this day'), style: context.text.titleLarge),
              WorkRows(advice: context.adviceFor(report!, day, farm)),
            ],
          ),
        ],
        FarmJobs(events: jobs),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.day});

  final DayForecast day;

  @override
  Widget build(BuildContext context) {
    final bool rainy = WeatherAdvice.isRainyDay(day);
    final ToneColors tone = context.tone(rainy ? AppTone.info : AppTone.success);
    final List<HourForecast> wet = day.hours.where(WeatherAdvice.isWet).toList();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: tone.soft, borderRadius: context.shape.card),
      child: Row(
        spacing: AppSpacing.sm,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: <Widget>[
                Text(
                  context.tr(day.words),
                  style: context.text.headlineMedium!.copyWith(color: tone.onSoft),
                ),
                for (final String line in <String>[
                  context.tr('{low} to {high}', <String, Object>{
                    'low': WeatherWords.degrees(day.low),
                    'high': WeatherWords.degrees(day.high),
                  }),
                  context.tr('Chance of rain: {n}', <String, Object>{
                    'n': WeatherWords.percent(day.rainChance),
                  }),
                  if (rainy)
                    context.tr('About {mm} of rain', <String, Object>{
                      'mm': WeatherWords.mm(day.rainMm),
                    }),
                  if (rainy && wet.isNotEmpty)
                    context.tr('Most likely from {from} to {to}', <String, Object>{
                      'from': WeatherAdvice.clock(wet.first.at.hour),
                      'to': WeatherAdvice.clock(wet.last.at.hour + 1),
                    }),
                ])
                  Text(line, style: context.text.bodyLarge!.copyWith(color: tone.onSoft)),
              ],
            ),
          ),
          AppPicture(day.sky.picture, size: 60),
        ],
      ),
    );
  }
}

/// Morning, afternoon and evening.
class _Parts extends StatelessWidget {
  const _Parts({required this.day});

  final DayForecast day;

  @override
  Widget build(BuildContext context) => ResponsiveGrid(
    minItemWidth: 100,
    maxColumns: 3,
    gap: AppSpacing.xs,
    children: <Widget>[
      for (final (String name, int from) in const <(String, int)>[
        ('Morning', 6),
        ('Afternoon', 12),
        ('Evening', 18),
      ])
        _part(context, name, <HourForecast>[
          for (final HourForecast h in day.hours)
            if (h.at.hour >= from && h.at.hour < from + 6) h,
        ]),
    ],
  );

  Widget _part(BuildContext context, String name, List<HourForecast> hours) {
    double? high;
    int? chance;
    HourForecast? worst;
    for (final HourForecast h in hours) {
      high = <double>[
        ?high,
        ?h.degrees,
      ].fold<double?>(null, (double? a, double b) => a == null || b > a ? b : a);
      final int? c = h.rainChance;
      if (c != null && (chance == null || c > chance)) {
        chance = c;
        worst = h;
      }
    }
    worst ??= hours.firstOrNull;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.surfaceMuted,
          borderRadius: context.shape.small,
        ),
        child: Column(
          spacing: 2,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(context.tr(name), style: context.text.titleMedium),
            ),
            if (worst != null)
              Semantics(
                label: context.tr(worst.sky.label),
                child: AppPicture(worst.sky.picture, size: 38),
              ),
            Text(WeatherWords.degrees(high), style: context.text.titleLarge),
            Text(
              context.tr('{n} rain', <String, Object>{'n': WeatherWords.percent(chance)}),
              textAlign: TextAlign.center,
              style: context.text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
