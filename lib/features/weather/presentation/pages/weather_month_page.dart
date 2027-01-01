import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_month.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/choose_place.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/farm_jobs.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/month_grid.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/old_forecast.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/weather_numbers.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/work_rows.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Today and the next 30 days. The further away, the less the page says.
class WeatherMonthPage extends StatefulWidget {
  const WeatherMonthPage({required this.farmId, super.key});

  final String? farmId;

  @override
  State<WeatherMonthPage> createState() => _WeatherMonthPageState();
}

class _WeatherMonthPageState extends State<WeatherMonthPage> {
  DateTime _chosen = AppClock.cambodia().dayOnly;

  @override
  Widget build(BuildContext context) {
    final Farm? farm = context.select((FarmsCubit c) => c.state.byId(widget.farmId));
    final WeatherState weather = context.watch<WeatherCubit>().state;
    final WeatherReport? report = weather.at(farm?.place);
    return AppPage(
      title: context.tr('Next 30 days'),
      subtitle: report == null ? null : context.placeAndTime(farm, report),
      bodyGap: AppSpacing.md,
      children: report != null
          ? _month(context, farm, report)
          : <Widget>[
              if (weather.needsPlace && farm?.place == null)
                ChoosePlace(farm: farm)
              else if (weather.statusAt(farm?.place) == LoadStatus.failed)
                AppErrorState(onRetry: context.read<WeatherCubit>().load)
              else
                const AppSkeleton(height: 320, radius: 28),
            ],
    );
  }

  List<Widget> _month(BuildContext context, Farm? farm, WeatherReport report) {
    final DateTime now = AppClock.cambodia();
    final bool old = report.isOld(now);
    final List<MonthDay> days = WeatherMonth.of(report, now);
    final List<FarmEvent> events = farm == null ? const <FarmEvent>[] : context.careOf(farm).events;
    final MonthDay chosen = days.firstWhere(
      (MonthDay d) => d.date.isSameDay(_chosen),
      orElse: () => days.first,
    );
    return <Widget>[
      if (old)
        OldForecast(farm: farm)
      else
        Text(
          WeatherMonth.summary(report, now).map(context.words).join(' '),
          style: context.text.titleMedium,
        ),
      MonthGrid(
        days: days,
        jobs: <DateTime>{for (final FarmEvent e in events) e.day.dayOnly},
        chosen: chosen.date,
        onChosen: (DateTime d) => setState(() => _chosen = d),
      ),
      Text(
        context.tr('Days far away can change. Check again each morning.'),
        style: context.text.bodyLarge,
      ),
      const MonthLegend(),
      _ChosenDay(
        day: chosen,
        advice: chosen.forecast == null
            ? const <WorkAdvice>[]
            : context.adviceFor(report, chosen.date, farm),
        events: <FarmEvent>[
          for (final FarmEvent e in events)
            if (e.day.isSameDay(chosen.date)) e,
        ],
        onOpen: () =>
            context.open(AppRoute.weatherDay, arguments: (farmId: farm?.id, day: chosen.date)),
      ),
      const WeatherCredit(),
    ];
  }
}

/// The day that the farmer tapped.
class _ChosenDay extends StatelessWidget {
  const _ChosenDay({
    required this.day,
    required this.advice,
    required this.events,
    required this.onOpen,
  });

  final MonthDay day;
  final List<WorkAdvice> advice;
  final List<FarmEvent> events;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final DayForecast? f = day.forecast;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.surfaceMuted,
        borderRadius: context.shape.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: <Widget>[
          Text(context.longDate(day.date), style: context.text.titleLarge),
          if (f == null) ...<Widget>[
            Text(context.tr(day.outlook!.label), style: context.text.titleMedium),
            Text(
              context.tr('This day is too far away to know more.'),
              style: context.text.bodyLarge,
            ),
          ] else ...<Widget>[
            Text('${context.tr(f.words)}. ${WeatherWords.rain(f)}', style: context.text.bodyLarge),
            if (day.level == DayLevel.mayChange)
              Text(context.tr(DayLevel.mayChange.label), style: context.text.titleMedium),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (final WorkAdvice a in advice)
                  MergeSemantics(
                    child: Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(context.tr(a.work.label), style: context.text.bodyLarge),
                        FitBadge(fit: a.fit),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          FarmJobs(events: events),
          if (f != null)
            AppButton.outlined(label: context.tr('See this day'), expand: true, onPressed: onOpen),
        ],
      ),
    );
  }
}
