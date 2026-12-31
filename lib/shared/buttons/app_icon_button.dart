import 'package:nff_farmer_app/core/core.dart';

/// A 48 px icon button. [label] is required because the icon
/// alone says nothing to a screen reader; it is also the tooltip.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.filled = false,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Adds a quiet brand fill.
  final bool filled;

  /// Shows a count over the icon when above zero.
  final int badgeCount;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: badgeCount > 0 ? '$label, $badgeCount new' : label,
    constraints: const BoxConstraints.tightFor(width: AppSpacing.touch, height: AppSpacing.touch),
    style: IconButton.styleFrom(
      backgroundColor: filled ? context.scheme.primaryContainer : null,
      foregroundColor: filled ? context.scheme.onPrimaryContainer : context.scheme.onSurface,
      shape: RoundedRectangleBorder(borderRadius: context.shape.small),
    ),
    icon: Badge(
      isLabelVisible: badgeCount > 0,
      backgroundColor: context.scheme.error,
      textColor: context.scheme.onError,
      label: Text(badgeCount > 99 ? '99+' : '$badgeCount'),
      child: Icon(icon),
    ),
  );
}
