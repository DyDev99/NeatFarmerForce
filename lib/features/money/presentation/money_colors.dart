import 'package:nff_farmer_app/core/core.dart';

/// Spent and earned. The pair stays apart for color-blind readers, and every
/// chart also writes the words.
extension MoneyColors on BuildContext {
  bool get _dark => theme.brightness == Brightness.dark;

  Color get spentColor => _dark ? const Color(0xFFE0A63F) : const Color(0xFFC98A1B);
  Color get earnedColor => _dark ? const Color(0xFF8BC65A) : const Color(0xFF2F7605);
}
