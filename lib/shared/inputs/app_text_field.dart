import 'package:flutter/services.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/inputs/field_label.dart';

/// A labelled text field that works alone or inside a [Form].
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.controller,
    this.initialValue,
    this.hint,
    this.helper,
    this.errorText,
    this.prefixIcon,
    this.prefixText,
    this.suffix,
    this.suffixText,
    this.optional = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.focusNode,
  }) : assert(controller == null || initialValue == null, 'Give a controller or a value, not both');

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;

  /// Guidance shown before anything goes wrong.
  final String? helper;

  /// Error from outside, for example from a server.
  final String? errorText;
  final IconData? prefixIcon;
  final String? prefixText;
  final Widget? suffix;
  final String? suffixText;
  final bool optional;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final FieldValidator? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => FieldLabel(
    label: label,
    optional: optional,
    child: TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      obscureText: obscureText,
      minLines: maxLines == 1 ? null : maxLines,
      maxLines: maxLines == 1 ? 1 : null,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUnfocus,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      style: context.text.bodyLarge!.copyWith(
        color: enabled ? context.scheme.onSurface : context.colors.textMuted,
      ),
      decoration: InputDecoration(
        hintText: hint,
        helperText: helper,
        errorText: errorText,
        prefixIcon: _prefix(context),
        suffixIcon: suffix,
        suffixText: suffixText,
        fillColor: enabled ? null : context.colors.surfaceMuted,
      ),
    ),
  );

  /// Text in front goes in as an icon, because Material hides `prefixText`
  /// until the field has focus.
  Widget? _prefix(BuildContext context) {
    if (prefixIcon != null) {
      return Icon(prefixIcon, size: 22);
    }
    return prefixText == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(start: 20, end: 10),
            child: Center(
              widthFactor: 1,
              child: Text(
                prefixText!,
                style: context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          );
  }
}
