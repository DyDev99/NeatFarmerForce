import 'package:flutter/services.dart';

import 'package:nff_farmer_app/core/utilities/formatters.dart';

/// Writes `120000` as `120,000` while a person types.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();

  static const int _maxDigits = 11;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final String digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) {
      return TextEditingValue.empty;
    }
    if (digits.length > _maxDigits) {
      return oldValue;
    }
    final String text = AppFormat.number(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
