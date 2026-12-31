import 'package:nff_farmer_app/core/core.dart';

/// A dot and a word. Quieter than a badge, for tables and long lists.
class StatusIndicator extends StatelessWidget {
  const StatusIndicator({required this.label, required this.tone, super.key});

  final String label;
  final AppTone tone;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: context.tone(tone).solid, shape: BoxShape.circle),
      ),
      const Gap.xs(),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelMedium,
        ),
      ),
    ],
  );
}

/// How far along something is, with the number written out.
class AppProgress extends StatelessWidget {
  const AppProgress({
    required this.label,
    required this.value,
    super.key,
    this.trailing,
    this.tone = AppTone.brand,
  }) : assert(value >= 0 && value <= 1, 'value goes from 0 to 1');

  final String label;
  final double value;
  final String? trailing;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final String amount = trailing ?? '${(value * 100).round()}%';
    return Semantics(
      label: '$label, $amount',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(label, style: context.text.labelMedium)),
              const Gap.xs(),
              Text(amount, style: context.text.titleSmall),
            ],
          ),
          const Gap.xs(),
          LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: context.tone(tone).solid,
            backgroundColor: context.colors.border,
          ),
        ],
      ),
    );
  }
}
