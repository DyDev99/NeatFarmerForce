import 'package:nff_farmer_app/core/core.dart';

/// A white round button that stays readable on a photo or a map.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon),
    constraints: const BoxConstraints.tightFor(width: AppSpacing.touch, height: AppSpacing.touch),
    style: IconButton.styleFrom(
      backgroundColor: context.scheme.surface,
      foregroundColor: context.colors.heading,
      shape: const CircleBorder(),
    ),
  );
}

/// A round ended button for photos, maps and page titles.
class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.quiet = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  /// Soft green instead of white, for use on a plain page.
  final bool quiet;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: icon == null ? null : Icon(icon, size: 24),
    label: Text(label),
    style: TextButton.styleFrom(
      minimumSize: const Size(64, AppSpacing.touch),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      shape: const StadiumBorder(),
      textStyle: context.text.titleMedium,
      backgroundColor: quiet ? context.colors.quiet : context.scheme.surface,
      foregroundColor: context.colors.heading,
    ),
  );
}
