import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Four kinds of work: good, be careful or wait, the best hours, and why.
class WorkRows extends StatelessWidget {
  const WorkRows({required this.advice, super.key});

  final List<WorkAdvice> advice;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[for (final WorkAdvice a in advice) _WorkRow(advice: a)],
  );
}

class _WorkRow extends StatelessWidget {
  const _WorkRow({required this.advice});

  final WorkAdvice advice;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: <Widget>[
          AppPicture(advice.work.picture, size: 40),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: <Widget>[
                // Side by side, or below each other when letters are large.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: <Widget>[
                    Text(context.tr(advice.work.label), style: context.text.titleMedium),
                    FitBadge(fit: advice.fit),
                  ],
                ),
                if (advice.best case final (String, Map<String, Object>) best)
                  Text(context.words(best), style: context.text.titleMedium),
                Text(context.words(advice.reason), style: context.text.bodyMedium),
                if (advice.hours.contains(WorkFit.good) ||
                    advice.hours.contains(WorkFit.careful)) ...<Widget>[
                  const Gap.xxs(),
                  SprayHours(hours: advice.hours),
                ],
                if (advice.work == WeatherWork.spray)
                  Text(
                    context.tr('Follow the product label first.'),
                    style: context.text.bodyMedium!.copyWith(fontWeight: AppFontWeight.semibold),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// An icon and a word, never only a color.
class FitBadge extends StatelessWidget {
  const FitBadge({required this.fit, super.key});

  final WorkFit fit;

  @override
  Widget build(BuildContext context) =>
      AppBadge(label: context.tr(fit.label), tone: fit.tone, icon: fit.icon);
}

/// From 6:00 to 18:00. Good hours are high, careful ones half as high.
class SprayHours extends StatelessWidget {
  const SprayHours({required this.hours, super.key});

  final List<WorkFit> hours;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.tr('Good hours: {hours}', <String, Object>{
      'hours': <String>[
        for (final (int i, WorkFit f) in hours.indexed)
          if (f == WorkFit.good) WeatherAdvice.clock(i + WeatherAdvice.morning),
      ].join(', '),
    }),
    child: ExcludeSemantics(
      child: Column(
        spacing: 2,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 3,
            children: <Widget>[
              for (final WorkFit f in hours)
                Expanded(
                  child: Container(
                    height: switch (f) {
                      WorkFit.good => 24,
                      WorkFit.careful => 13,
                      _ => 5,
                    },
                    decoration: BoxDecoration(
                      color: switch (f) {
                        WorkFit.good || WorkFit.careful => context.tone(f.tone).solid,
                        _ => context.colors.borderStrong,
                      },
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final int hour in const <int>[6, 12, 18])
                Text(WeatherAdvice.clock(hour), style: context.text.bodySmall),
            ],
          ),
        ],
      ),
    ),
  );
}
