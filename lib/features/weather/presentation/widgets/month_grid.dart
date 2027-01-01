import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_month.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

const double _gap = 4;

/// Weeks from Monday to Sunday. Sure days are filled, days that may change
/// have a dashed line, and far days lie together under a pattern.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    required this.days,
    required this.jobs,
    required this.chosen,
    required this.onChosen,
    super.key,
  });

  /// In order, without gaps.
  final List<MonthDay> days;
  final Set<DateTime> jobs;
  final DateTime chosen;
  final ValueChanged<DateTime> onChosen;

  @override
  Widget build(BuildContext context) {
    final int before = days.first.date.weekday - 1;
    final int weeks = ((before + days.length) / 7).ceil();
    final double height = 64 * math.max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int d = 1; d <= 7; d++)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.weekdayShort(d), style: context.text.bodyMedium),
                ),
              ),
          ],
        ),
        for (int w = 0; w < weeks; w++)
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _week(w * 7 - before),
            ),
          ),
      ],
    );
  }

  List<Widget> _week(int first) {
    final List<Widget> cells = <Widget>[];
    int i = first;
    while (i < first + 7) {
      if (cells.isNotEmpty) {
        cells.add(const SizedBox(width: _gap));
      }
      if (i < 0 || i >= days.length) {
        cells.add(const Expanded(flex: 100, child: SizedBox()));
        i++;
        continue;
      }
      final MonthDay day = days[i];
      int end = i + 1;
      if (day.level == DayLevel.outlook) {
        while (end < first + 7 && end < days.length && days[end].outlook == day.outlook) {
          end++;
        }
        cells.add(
          Expanded(
            flex: (end - i) * 100 + (end - i - 1) * 8,
            child: _FarDays(
              days: days.sublist(i, end),
              jobs: jobs,
              chosen: chosen,
              onChosen: onChosen,
            ),
          ),
        );
      } else {
        cells.add(
          Expanded(
            flex: 100,
            child: _Day(
              day: day,
              hasJob: jobs.contains(day.date.dayOnly),
              chosen: day.date.isSameDay(chosen),
              onTap: () => onChosen(day.date),
            ),
          ),
        );
      }
      i = end;
    }
    return cells;
  }
}

String _spoken(BuildContext context, MonthDay d, {required bool hasJob}) => <String>[
  context.longDate(d.date),
  context.tr(d.level.label),
  if (d.forecast case final DayForecast f) ...<String>[
    context.tr(f.words),
    context.tr('Chance of rain: {n}', <String, Object>{'n': WeatherWords.percent(f.rainChance)}),
  ] else
    context.tr(d.outlook!.label),
  if (hasJob) context.tr('Farm job'),
].join('. ');

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.hasJob, required this.chosen, required this.onTap});

  final MonthDay day;
  final bool hasJob;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DayForecast f = day.forecast!;
    final bool rainy = WeatherAdvice.isRainyDay(f);
    return Semantics(
      button: true,
      selected: chosen,
      label: _spoken(context, day, hasJob: hasJob),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          painter: LevelPainter.of(context, day.level, wet: rainy, chosen: chosen),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _Number(date: day.date, hasJob: hasJob),
                  AppPicture(f.sky.picture, size: 24),
                  Text(
                    WeatherWords.percent(f.rainChance),
                    style: context.text.bodySmall!.copyWith(color: context.scheme.onSurface),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.date, required this.hasJob});

  final DateTime date;
  final bool hasJob;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 3,
    children: <Widget>[
      Text(
        '${date.day}',
        style: context.text.bodyLarge!.copyWith(
          fontWeight: date.isSameDay(AppClock.cambodia()) ? AppFontWeight.bold : null,
          color: context.scheme.onSurface,
        ),
      ),
      if (hasJob) const JobMark(),
    ],
  );
}

/// A farm job stands on this day.
class JobMark extends StatelessWidget {
  const JobMark({super.key});

  @override
  Widget build(BuildContext context) =>
      Icon(AppIcons.job, size: 13, color: context.tone(AppTone.warning).solid);
}

/// Days of one week with the same outlook, under one word.
class _FarDays extends StatelessWidget {
  const _FarDays({
    required this.days,
    required this.jobs,
    required this.chosen,
    required this.onChosen,
  });

  final List<MonthDay> days;
  final Set<DateTime> jobs;
  final DateTime chosen;
  final ValueChanged<DateTime> onChosen;

  @override
  Widget build(BuildContext context) {
    final RainOutlook outlook = days.first.outlook!;
    final Color ink = context.scheme.onSurface;
    return CustomPaint(
      painter: LevelPainter.of(
        context,
        DayLevel.outlook,
        wet: outlook == RainOutlook.wetter,
        chosen: false,
      ),
      child: Stack(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final MonthDay d in days)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: d.date.isSameDay(chosen),
                    label: _spoken(context, d, hasJob: jobs.contains(d.date.dayOnly)),
                    excludeSemantics: true,
                    onTap: () => onChosen(d.date),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChosen(d.date),
                      child: Container(
                        alignment: Alignment.topCenter,
                        padding: const EdgeInsets.only(top: 4, left: 2, right: 2),
                        decoration: d.date.isSameDay(chosen)
                            ? BoxDecoration(
                                border: Border.all(color: context.scheme.primary, width: 3),
                                borderRadius: context.shape.small,
                              )
                            : null,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Number(date: d.date, hasJob: jobs.contains(d.date.dayOnly)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Positioned(
            left: 4,
            right: 4,
            bottom: 6,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: context.scheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      spacing: 3,
                      children: <Widget>[
                        Icon(outlook.icon, size: 15, color: ink),
                        // One day has room for the picture only. Its words
                        // stand below when it is tapped.
                        if (days.length > 1)
                          Text(
                            context.tr(days.length > 3 ? outlook.label : outlook.short),
                            style: context.text.labelSmall!.copyWith(color: ink),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the three looks mean.
class MonthLegend extends StatelessWidget {
  const MonthLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.xs,
    children: <Widget>[
      for (final DayLevel level in DayLevel.values)
        _entry(
          context,
          CustomPaint(
            size: const Size.square(22),
            painter: LevelPainter.of(context, level, wet: false, chosen: false),
          ),
          level.label,
        ),
      _entry(context, const JobMark(), 'Farm job'),
    ],
  );

  static Widget _entry(BuildContext context, Widget mark, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: <Widget>[
      mark,
      Flexible(child: Text(context.tr(label), style: context.text.bodyMedium)),
    ],
  );
}

/// Full color, a dashed line, or stripes.
class LevelPainter extends CustomPainter {
  const LevelPainter({
    required this.level,
    required this.fill,
    required this.ground,
    required this.line,
    required this.chosen,
    required this.radius,
  });

  factory LevelPainter.of(
    BuildContext context,
    DayLevel level, {
    required bool wet,
    required bool chosen,
  }) => LevelPainter(
    level: level,
    fill: context.tone(wet ? AppTone.info : AppTone.success).soft,
    ground: context.scheme.surface,
    line: context.colors.borderStrong,
    chosen: chosen ? context.scheme.primary : null,
    radius: context.shape.small,
  );

  final DayLevel level;
  final Color fill;
  final Color ground;
  final Color line;

  /// The frame of the chosen day.
  final Color? chosen;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect box = radius.toRRect(Offset.zero & size);
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = line;
    switch (level) {
      case DayLevel.forecast:
        canvas.drawRRect(box, Paint()..color = fill);
      case DayLevel.mayChange:
        canvas.drawRRect(
          box,
          Paint()..color = Color.alphaBlend(fill.withValues(alpha: .35), ground),
        );
        for (final PathMetric m in (Path()..addRRect(box.deflate(1))).computeMetrics()) {
          for (double at = 0; at < m.length; at += 8) {
            canvas.drawPath(m.extractPath(at, at + 4.5), pen);
          }
        }
      case DayLevel.outlook:
        canvas
          ..save()
          ..clipRRect(box)
          ..drawRRect(box, Paint()..color = ground);
        final Paint stripe = Paint()
          ..color = fill
          ..strokeWidth = 6;
        for (double x = -size.height; x < size.width; x += 14) {
          canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), stripe);
        }
        canvas.restore();
    }
    if (chosen != null) {
      canvas.drawRRect(
        box.deflate(1.5),
        pen
          ..color = chosen!
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(LevelPainter old) =>
      old.level != level ||
      old.fill != fill ||
      old.ground != ground ||
      old.line != line ||
      old.chosen != chosen ||
      old.radius != radius;
}
