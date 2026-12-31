import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/inputs/app_option.dart';
import 'package:nff_farmer_app/shared/inputs/field_label.dart';

/// A dropdown for up to about ten options. For more, use
/// `AppSearchableDropdown`.
class AppDropdown<T extends Object> extends StatelessWidget {
  const AppDropdown({
    required this.label,
    required this.options,
    required this.onChanged,
    super.key,
    this.value,
    this.hint = 'Choose one',
    this.helper,
    this.optional = false,
    this.validator,
  });

  final String label;
  final List<AppOption<T>> options;
  final T? value;

  /// A null callback disables the field.
  final ValueChanged<T?>? onChanged;
  final String hint;
  final String? helper;
  final bool optional;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) => FieldLabel(
    label: label,
    optional: optional,
    child: DropdownButtonFormField<T>(
      // A new key makes the field follow a value that changes from outside.
      key: ValueKey<T?>(value),
      initialValue: value,
      isExpanded: true,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUnfocus,
      icon: const Icon(AppIcons.expand),
      borderRadius: context.shape.card,
      style: context.text.bodyLarge,
      hint: Text(hint, style: context.text.bodyLarge!.copyWith(color: context.colors.textMuted)),
      decoration: InputDecoration(helperText: helper),
      onChanged: onChanged,
      items: <DropdownMenuItem<T>>[
        for (final AppOption<T> option in options)
          DropdownMenuItem<T>(
            value: option.value,
            child: Row(
              children: <Widget>[
                if (option.icon != null) ...<Widget>[
                  Icon(option.icon, size: 20, color: context.colors.textMuted),
                  const Gap.xs(),
                ],
                Expanded(child: Text(option.label, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
      ],
    ),
  );
}
