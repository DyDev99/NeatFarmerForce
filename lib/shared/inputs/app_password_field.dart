import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/inputs/app_text_field.dart';

/// A password field that owns its own show and hide state.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.label = 'Password',
    this.controller,
    this.helper,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.isNew = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? helper;
  final String? errorText;
  final FieldValidator? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Lets password managers offer to create one.
  final bool isNew;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: widget.label,
    controller: widget.controller,
    helper: widget.helper,
    errorText: widget.errorText,
    validator: widget.validator,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    obscureText: _hidden,
    prefixIcon: AppIcons.lock,
    autofillHints: <String>[
      if (widget.isNew) AutofillHints.newPassword else AutofillHints.password,
    ],
    suffix: IconButton(
      tooltip: _hidden ? 'Show password' : 'Hide password',
      onPressed: () => setState(() => _hidden = !_hidden),
      icon: Icon(_hidden ? AppIcons.show : AppIcons.hide),
    ),
  );
}
