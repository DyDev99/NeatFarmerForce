import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class WeatherTab extends StatelessWidget {
  const WeatherTab({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<WeatherCubit, WeatherState>(
    builder: (BuildContext context, WeatherState state) {
      final WeatherReport? report = state.report;
      final Place? place = context.watch<PlacesCubit>().state?.find(
        context.watch<AccountCubit>().state?.placeCode ?? '',
      );
      return AppPage(
        title: context.tr('Weather'),
        subtitle: report == null
            ? null
            : context.tr('{place}, updated {time}', <String, Object>{
                'place': place?.name(LanguageScope.of(context)) ?? context.tr('Your village'),
                'time': report.updated,
              }),
        showBack: false,
        children: <Widget>[
          if (report == null && state.status == LoadStatus.failed)
            AppErrorState(onRetry: context.read<WeatherCubit>().load)
          else if (report == null)
            const AppSkeleton(height: 240, radius: 28)
          else ...<Widget>[
            _SprayCard(report: report),
            const Gap(20),
            _Numbers(report: report),
            const Gap(20),
            Text(context.tr('Next days'), style: context.text.titleLarge),
            const Gap(6),
            for (final DayForecast day in report.days) _DayRow(day: day),
          ],
        ],
      );
    },
  );
}

/// The one question farmers ask first: can I spray now?
class _SprayCard extends StatelessWidget {
  const _SprayCard({required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppLook.light.palette;
    final TextStyle light = context.text.bodyMedium!.copyWith(color: p.onPrimary);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(8),
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(context.tr('Good for spraying'), style: light.copyWith(color: p.selected)),
                    Text(
                      context.tr(report.sprayTitle),
                      style: context.text.headlineMedium!.copyWith(color: p.onPrimary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.wb_sunny_outlined, size: 52, color: p.accent),
            ],
          ),
          const Gap.xs(),
          Text(context.tr(report.sprayNote), style: light),
          const Gap(20),
          Semantics(
            label: context.tr('Good hours are 6 to 10 and 16 to 18'),
            child: ExcludeSemantics(
              child: _Hours(good: report.goodHours, style: light),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours({required this.good, required this.style});

  final List<bool> good;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: AppSpacing.xxs,
        children: <Widget>[
          for (final bool ok in good)
            Expanded(
              child: Container(
                height: ok ? 40 : 16,
                decoration: BoxDecoration(
                  color: ok ? const Color(0xFF45A015) : AppLook.light.palette.accent,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          for (final String hour in const <String>['6:00', '10:00', '14:00', '18:00'])
            Text(hour, style: style),
        ],
      ),
    ],
  );
}

class _Numbers extends StatelessWidget {
  const _Numbers({required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      for (final (String value, String label) in <(String, String)>[
        ('${report.degrees}°', 'hottest'),
        ('${report.rainChance}%', 'chance of rain'),
        ('${report.windKmh} km/h', 'wind now'),
      ])
        Expanded(
          child: Column(
            children: <Widget>[
              FittedBox(child: Text(value, style: context.text.headlineMedium)),
              Text(context.tr(label), textAlign: TextAlign.center, style: context.text.bodyMedium),
            ],
          ),
        ),
    ],
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});

  final DayForecast day;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.border)),
    ),
    child: Row(
      children: <Widget>[
        Expanded(flex: 3, child: Text(context.tr(day.day), style: context.text.titleMedium)),
        Icon(
          day.sky == Sky.sun ? AppIcons.sun : Icons.water_drop_outlined,
          color: context.tone(day.sky == Sky.sun ? AppTone.warning : AppTone.info).solid,
        ),
        const Gap.sm(),
        Expanded(
          flex: 4,
          child: Text(
            context.tr(day.words),
            style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
          ),
        ),
        Text('${day.degrees}°', style: context.text.titleMedium),
      ],
    ),
  );
}
