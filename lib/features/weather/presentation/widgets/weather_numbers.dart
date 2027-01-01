import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The hour we are in: heat, rain, wind and damp.
class NowNumbers extends StatelessWidget {
  const NowNumbers({required this.report, super.key});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final DateTime now = AppClock.cambodia();
    final HourForecast? hour = report.hourOf(now);
    final DayForecast? today = report.dayOf(now);
    final List<(IconData, String, String)> values = <(IconData, String, String)>[
      (AppIcons.heat, WeatherWords.degrees(hour?.degrees), 'now'),
      (AppIcons.people, WeatherWords.degrees(hour?.feelsLike), 'feels like'),
      (AppIcons.umbrella, WeatherWords.percent(today?.rainChance), 'chance of rain today'),
      (AppIcons.waterDrop, WeatherWords.mm(today?.rainMm), 'rain today'),
      (AppIcons.wind, WeatherWords.kmh(hour?.windKmh), 'wind now'),
      (AppIcons.damp, WeatherWords.percent(hour?.humidity), 'humidity'),
    ];
    return ResponsiveGrid(
      minItemWidth: 96,
      maxColumns: 3,
      gap: AppSpacing.sm,
      children: <Widget>[
        for (final (IconData icon, String value, String label) in values)
          MergeSemantics(
            child: Column(
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: AppSpacing.xxs,
                    children: <Widget>[
                      Icon(icon, size: AppIcons.sm, color: context.colors.textMuted),
                      Text(value, style: context.text.titleLarge),
                    ],
                  ),
                ),
                Text(
                  context.tr(label),
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The next 24 hours, to scroll sideways.
class HourStrip extends StatelessWidget {
  const HourStrip({required this.report, super.key});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      spacing: AppSpacing.xs,
      children: <Widget>[
        for (final HourForecast h in report.hoursFrom(AppClock.cambodia(), 24))
          MergeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: context.colors.surfaceMuted,
                borderRadius: context.shape.small,
              ),
              child: Column(
                spacing: 3,
                children: <Widget>[
                  Text('${h.at.hour}:00', style: context.text.bodyMedium),
                  Semantics(
                    label: context.tr(h.sky.label),
                    child: AppPicture(h.sky.picture, size: 30),
                  ),
                  Text(WeatherWords.degrees(h.degrees), style: context.text.titleMedium),
                  _Small(
                    icon: AppIcons.waterDrop,
                    name: 'chance of rain',
                    value: WeatherWords.percent(h.rainChance),
                  ),
                  _Small(
                    icon: AppIcons.wind,
                    name: 'wind',
                    value: h.windKmh == null ? '–' : '${h.windKmh!.round()}',
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _Small extends StatelessWidget {
  const _Small({required this.icon, required this.name, required this.value});

  final IconData icon;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 3,
    children: <Widget>[
      Icon(
        icon,
        size: 15,
        color: context.tone(AppTone.info).solid,
        semanticLabel: context.tr(name),
      ),
      Text(value, style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface)),
    ],
  );
}

/// The days after today. Each opens its own page.
class DayRows extends StatelessWidget {
  const DayRows({required this.days, required this.farm, super.key});

  final List<DayForecast> days;
  final Farm? farm;

  @override
  Widget build(BuildContext context) {
    final DateTime now = AppClock.cambodia();
    return Column(
      children: <Widget>[
        for (final DayForecast d in days)
          MergeSemantics(
            child: InkWell(
              onTap: () =>
                  context.open(AppRoute.weatherDay, arguments: (farmId: farm?.id, day: d.date)),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.border)),
                ),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: Text(
                        d.date.isSameDay(now) ? context.tr('Today') : context.weekday(d.date),
                        style: context.text.titleMedium,
                      ),
                    ),
                    Semantics(
                      label: context.tr(d.sky.label),
                      child: AppPicture(d.sky.picture, size: 30),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        WeatherWords.rain(d),
                        style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
                      ),
                    ),
                    Text(WeatherWords.degrees(d.low), style: context.text.bodyMedium),
                    Text(WeatherWords.degrees(d.high), style: context.text.titleMedium),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Closed at first. For those who want to know more.
class MoreNumbers extends StatefulWidget {
  const MoreNumbers({required this.report, super.key});

  final WeatherReport report;

  @override
  State<MoreNumbers> createState() => _MoreNumbersState();
}

class _MoreNumbersState extends State<MoreNumbers> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final DateTime now = AppClock.cambodia();
    final WeatherReport r = widget.report;
    final HourForecast? hour = r.hourOf(now);
    final DayForecast? today = r.dayOf(now);
    final double? soil = hour?.soilMoisture;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: context.colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: _open,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(context.tr('More numbers'), style: context.text.titleLarge),
                    ),
                    Icon(
                      _open ? AppIcons.collapse : AppIcons.expand,
                      color: context.colors.heading,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            for (final (String label, String value) in <(String, String)>[
              ('Strongest gusts today', WeatherWords.kmh(today?.gustKmh)),
              ('Sun strength (UV)', today?.uv == null ? '–' : '${today!.uv!.round()}'),
              ('Water in the soil', WeatherWords.percent(soil == null ? null : soil * 100)),
              (
                'Water lost from the soil today (ET0)',
                today?.et0Mm == null ? '–' : '${today!.et0Mm!.toStringAsFixed(1)} mm',
              ),
              ('Sunrise', WeatherWords.time(today?.sunrise)),
              ('Sunset', WeatherWords.time(today?.sunset)),
              ('Rain in the last 7 days', WeatherWords.mm(r.rainLastWeek(now))),
            ])
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      Expanded(child: Text(context.tr(label), style: context.text.bodyLarge)),
                      Text(value, style: context.text.titleMedium),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// The licence of the numbers asks for this line.
class WeatherCredit extends StatelessWidget {
  const WeatherCredit({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      onTap: () => context.openOutside(Uri.https('open-meteo.com', '/'), 'open-meteo.com'),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.touch),
        alignment: Alignment.centerLeft,
        child: Text(
          context.tr('Weather data by Open-Meteo.com'),
          style: context.text.bodyMedium!.copyWith(
            color: context.colors.heading,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    ),
  );
}
