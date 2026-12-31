import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/money/presentation/money_colors.dart';

/// Spent and earned side by side for each month. Tap a month to read it.
class MonthChart extends StatelessWidget {
  const MonthChart({
    required this.months,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<MonthMoney> months;
  final int selected;
  final ValueChanged<int> onSelected;

  static const double _height = 132;

  @override
  Widget build(BuildContext context) {
    final int top = months.fold<int>(
      1,
      (int t, MonthMoney m) => <int>[t, m.spent, m.earned].reduce((int a, int b) => a > b ? a : b),
    );
    return Row(
      spacing: AppSpacing.xxs,
      children: <Widget>[
        for (final (int i, MonthMoney month) in months.indexed)
          Expanded(child: _column(context, i, month, top)),
      ],
    );
  }

  Widget _column(BuildContext context, int index, MonthMoney month, int top) {
    final bool on = index == selected;
    Widget bar(int value, Color color) => Container(
      width: 18,
      height: _height * value / top,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
    return Semantics(
      button: true,
      selected: on,
      label:
          '${context.monthName(month.month)}. '
          '${context.tr('Spent')} ${AppFormat.riel(month.spent)}, '
          '${context.tr('Earned').toLowerCase()} ${AppFormat.riel(month.earned)}',
      excludeSemantics: true,
      child: Material(
        color: on ? context.colors.quiet : Colors.transparent,
        borderRadius: context.shape.small,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(index),
          child: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: _height,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      height: _height,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 2,
                        children: <Widget>[
                          bar(month.spent, context.spentColor),
                          bar(month.earned, context.earnedColor),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(height: 1, color: context.colors.textMuted),
                const Gap(6),
                FittedBox(
                  child: Text(
                    context.monthShort(month.month),
                    style: on
                        ? context.text.titleSmall
                        : context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
