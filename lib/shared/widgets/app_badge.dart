import 'package:nff_farmer_app/core/core.dart';

/// A small label with a meaning: a status, a count or a category.
class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    super.key,
    this.tone = AppTone.neutral,
    this.icon,
    this.solid = false,
  });

  final String label;
  final AppTone tone;
  final IconData? icon;

  /// Strong fill. Keep it for things that need action.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = context.tone(tone);
    final Color ink = solid ? colors.onSolid : colors.onSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: solid ? colors.solid : colors.soft,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[Icon(icon, size: 15, color: ink), const Gap.xxs()],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall!.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
