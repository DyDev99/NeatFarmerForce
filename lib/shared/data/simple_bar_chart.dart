import 'package:nff_farmer_app/core/core.dart';

/// One bar of a [SimpleBarChart].
@immutable
class BarPoint {
  const BarPoint({required this.label, required this.value, this.highlighted = false});

  final String label;
  final double value;
  final bool highlighted;
}

/// A small bar chart for one series. It starts at zero and writes the value
/// on every bar, so it needs no axis. For anything richer, use a chart
/// package inside a `DashboardCard`.
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({
    required this.points,
    required this.formatValue,
    super.key,
    this.height = 160,
  });

  final List<BarPoint> points;
  final String Function(double value) formatValue;
  final double height;

  @override
  Widget build(BuildContext context) {
    final double top = points.fold<double>(0, (double m, BarPoint p) => p.value > m ? p.value : m);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final (int i, BarPoint point) in points.indexed) ...<Widget>[
            if (i > 0) const Gap.xs(),
            Expanded(
              child: Semantics(
                label: '${point.label}, ${formatValue(point.value)}',
                excludeSemantics: true,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatValue(point.value),
                        style: context.text.labelSmall!.copyWith(
                          color: point.highlighted
                              ? context.scheme.onSurface
                              : context.colors.textMuted,
                        ),
                      ),
                    ),
                    const Gap.xxs(),
                    Flexible(
                      child: FractionallySizedBox(
                        heightFactor: top == 0 ? 0 : (point.value / top).clamp(.02, 1),
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 40),
                          decoration: BoxDecoration(
                            color: point.highlighted
                                ? context.scheme.primary
                                : context.tone(AppTone.success).solid.withValues(alpha: .45),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                    Container(height: 1, color: context.colors.borderStrong),
                    const Gap.xxs(),
                    Text(point.label, maxLines: 1, style: context.text.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
