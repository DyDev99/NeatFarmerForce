import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/cards/app_card.dart';
import 'package:nff_farmer_app/shared/widgets/icon_tile.dart';

/// Where a number is heading.
enum TrendDirection { up, down, flat }

/// A change against an earlier period.
///
/// [isGood] is separate from the direction: costs going down is good news.
@immutable
class KpiTrend {
  const KpiTrend({required this.label, required this.direction, required this.isGood});

  final String label;
  final TrendDirection direction;
  final bool isGood;

  IconData get icon => switch (direction) {
    TrendDirection.up => AppIcons.up,
    TrendDirection.down => AppIcons.down,
    TrendDirection.flat => AppIcons.flat,
  };

  AppTone get tone => switch ((direction, isGood)) {
    (TrendDirection.flat, _) => AppTone.neutral,
    (_, true) => AppTone.success,
    (_, false) => AppTone.danger,
  };
}

/// One number that matters, with its change.
class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.label,
    required this.value,
    super.key,
    this.icon,
    this.trend,
    this.caption,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final KpiTrend? trend;

  /// Shown when there is no trend, or next to it: "since last month".
  final String? caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: context.text.labelMedium!.copyWith(color: context.colors.textMuted),
              ),
            ),
            if (icon != null) IconTile(icon: icon!, size: 32),
          ],
        ),
        const Gap.xs(),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, maxLines: 1, style: context.text.headlineLarge),
        ),
        if (trend != null || caption != null) ...<Widget>[
          const Gap.xxs(),
          _TrendLine(trend: trend, caption: caption),
        ],
      ],
    ),
  );
}

class _TrendLine extends StatelessWidget {
  const _TrendLine({required this.trend, required this.caption});

  final KpiTrend? trend;
  final String? caption;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.xxs,
    children: <Widget>[
      if (trend != null) ...<Widget>[
        Icon(trend!.icon, size: 16, color: context.tone(trend!.tone).solid),
        Text(
          trend!.label,
          style: context.text.labelSmall!.copyWith(color: context.tone(trend!.tone).solid),
        ),
      ],
      if (caption != null) Text(caption!, style: context.text.bodySmall),
    ],
  );
}
