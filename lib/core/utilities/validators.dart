/// Returns an error message, or null when the value is fine.
typedef FieldValidator = String? Function(String? value);

/// Field rules that say what to do, not only what is wrong.
abstract final class Validators {
  static FieldValidator required(String what) =>
      (String? v) => (v ?? '').trim().isEmpty ? 'Enter $what' : null;

  static String? email(String? v) {
    final String value = (v ?? '').trim();
    if (value.isEmpty) {
      return 'Enter an email address';
    }
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
        ? null
        : 'Use an address like name@company.com';
  }

  static FieldValidator minLength(int length) =>
      (String? v) => (v ?? '').length < length ? 'Use at least $length characters' : null;

  static String? positiveNumber(String? v) {
    final double? value = double.tryParse((v ?? '').replaceAll(',', ''));
    return value == null || value <= 0 ? 'Enter an amount above 0' : null;
  }

  /// Runs rules in order and returns the first message.
  static FieldValidator all(List<FieldValidator> rules) => (String? v) {
    for (final FieldValidator rule in rules) {
      final String? message = rule(v);
      if (message != null) {
        return message;
      }
    }
    return null;
  };
}
