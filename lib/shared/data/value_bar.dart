import 'package:nff_farmer_app/core/core.dart';

/// A name, a number and a bar, for comparing a few amounts.
class ValueBar extends StatelessWidget {
  const ValueBar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
    super.key,
  });

  final String label;
  final String value;

  /// Of the longest bar, 0 to 1.
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, $value',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(label, style: context.text.titleMedium)),
              Text(value, style: context.text.bodyLarge),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0, 1),
              child: Container(
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
