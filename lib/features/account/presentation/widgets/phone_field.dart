import 'package:flutter/services.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// A Cambodian phone number, without the zero at the start.
class PhoneField extends StatelessWidget {
  const PhoneField({required this.controller, super.key, this.errorText, this.onSubmitted});

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onSubmitted;

  static bool isValid(String text) {
    final int digits = text.replaceAll(RegExp('[^0-9]'), '').length;
    return digits >= 8 && digits <= 10;
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: context.tr('Phone number'),
    controller: controller,
    errorText: errorText,
    hint: '12 345 678',
    prefixText: '+855',
    keyboardType: TextInputType.phone,
    autofillHints: const <String>[AutofillHints.telephoneNumberNational],
    inputFormatters: <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp('[0-9 ]')),
      LengthLimitingTextInputFormatter(13),
    ],
    onSubmitted: onSubmitted,
    validator: (String? v) =>
        isValid(v ?? '') ? null : context.tr('Enter all numbers, like 12 345 678'),
  );
}
