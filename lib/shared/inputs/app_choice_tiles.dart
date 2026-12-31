import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/inputs/app_option.dart';

/// A checkbox whose whole row can be tapped. A null [value] shows the mixed
/// state of a "select all" box.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.description,
  });

  final String label;
  final String? description;
  final bool? value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: value,
    tristate: value == null,
    onChanged: onChanged == null ? null : (bool? v) => onChanged!(v ?? value == null),
    title: Text(label, style: context.text.bodyLarge),
    subtitle: description == null ? null : Text(description!, style: context.text.bodyMedium),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
    horizontalTitleGap: AppSpacing.xs,
  );
}

/// Pick exactly one of a few options.
class AppRadioGroup<T extends Object> extends StatelessWidget {
  const AppRadioGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<AppOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (T? v) {
      if (v != null) {
        onChanged(v);
      }
    },
    child: Column(
      children: <Widget>[
        for (final AppOption<T> option in options)
          RadioListTile<T>(
            value: option.value,
            title: Text(option.label, style: context.text.bodyLarge),
            subtitle: option.description == null
                ? null
                : Text(option.description!, style: context.text.bodyMedium),
            contentPadding: EdgeInsets.zero,
            horizontalTitleGap: AppSpacing.xs,
          ),
      ],
    ),
  );
}

/// A setting that takes effect at once.
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.description,
    this.icon,
  });

  final String label;
  final String? description;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    title: Text(label, style: context.text.bodyLarge),
    subtitle: description == null ? null : Text(description!, style: context.text.bodyMedium),
    secondary: icon == null ? null : Icon(icon, color: context.colors.textMuted),
    contentPadding: EdgeInsets.zero,
  );
}

/// Two to four short options side by side.
class AppSegmented<T extends Object> extends StatelessWidget {
  const AppSegmented({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<AppOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<T>(
    segments: <ButtonSegment<T>>[
      for (final AppOption<T> option in options)
        ButtonSegment<T>(
          value: option.value,
          label: FittedBox(fit: BoxFit.scaleDown, child: Text(option.label, maxLines: 1)),
        ),
    ],
    selected: <T>{value},
    showSelectedIcon: false,
    onSelectionChanged: (Set<T> v) => onChanged(v.first),
    style: SegmentedButton.styleFrom(
      minimumSize: const Size(0, AppSpacing.touch),
      textStyle: context.text.titleSmall,
      selectedBackgroundColor: context.scheme.primary,
      selectedForegroundColor: context.scheme.onPrimary,
      foregroundColor: context.scheme.onSurface,
      side: BorderSide(color: context.scheme.outline),
      shape: RoundedRectangleBorder(borderRadius: context.shape.control),
    ),
  );
}
