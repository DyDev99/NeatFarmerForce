import 'package:nff_farmer_app/core/core.dart';

/// A chip that can be on or off.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.icon,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color ink = selected ? context.scheme.onPrimary : context.scheme.onSurface;
    return FilterChip(
      label: Text(label),
      avatar: icon == null ? null : Icon(icon, size: AppIcons.sm, color: ink),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: icon == null,
      checkmarkColor: ink,
      labelStyle: context.text.labelMedium!.copyWith(color: ink),
      backgroundColor: context.scheme.surface,
      selectedColor: context.scheme.primary,
      side: BorderSide(color: selected ? context.scheme.primary : context.scheme.outline),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    );
  }
}

/// A value that can be taken away, such as an active filter.
class AppInputChip extends StatelessWidget {
  const AppInputChip({required this.label, required this.onRemoved, super.key});

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) => InputChip(
    label: Text(label),
    onDeleted: onRemoved,
    deleteButtonTooltipMessage: 'Remove $label',
    deleteIcon: const Icon(AppIcons.close, size: AppIcons.sm),
    deleteIconColor: context.scheme.onPrimaryContainer,
    labelStyle: context.text.labelMedium!.copyWith(color: context.scheme.onPrimaryContainer),
    backgroundColor: context.scheme.primaryContainer,
    side: BorderSide.none,
    shape: const StadiumBorder(),
  );
}
