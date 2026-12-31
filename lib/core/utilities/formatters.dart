import 'package:nff_farmer_app/core/extensions/date_extensions.dart';

/// Formatting for sample screens. Replace with `package:intl` when an app
/// needs more than one locale.
abstract final class AppFormat {
  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// `1234567` becomes `1,234,567`.
  static String number(num value, {int decimals = 0}) {
    final List<String> parts = value.abs().toStringAsFixed(decimals).split('.');
    final String whole = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (Match m) => '${m[1]},',
    );
    final String sign = value < 0 ? '−' : '';
    return parts.length == 1 ? '$sign$whole' : '$sign$whole.${parts[1]}';
  }

  /// `895,000`. The page says once that amounts are in riel.
  static String riel(int value) => number(value);

  /// `0.8`, or `0.84` when the second decimal matters.
  static String hectares(double value) {
    final String two = value.toStringAsFixed(2);
    return two.endsWith('0') ? two.substring(0, two.length - 1) : two;
  }

  static String usd(num value) =>
      '${value < 0 ? '−' : ''}\$${number(value.abs(), decimals: value % 1 == 0 ? 0 : 2)}';

  static String percent(double value) => '${number(value, decimals: 1)}%';

  /// `6 Jan 2027`
  static String date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// `08:05`
  static String time(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// `Just now`, `12 min ago`, `3 h ago`, `Yesterday`, then the date.
  static String ago(DateTime then, {DateTime? now}) {
    final DateTime today = now ?? DateTime.now();
    final Duration gap = today.difference(then);
    if (gap.inMinutes < 1) {
      return 'Just now';
    }
    if (gap.inMinutes < 60) {
      return '${gap.inMinutes} min ago';
    }
    if (then.isSameDay(today)) {
      return '${gap.inHours} h ago';
    }
    if (then.isSameDay(today.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    }
    return date(then);
  }

  /// `Sok Dara` becomes `SD`.
  static String initials(String name) {
    final List<String> words = name.trim().split(RegExp(r'\s+'));
    if (words.first.isEmpty) {
      return '?';
    }
    return words.take(2).map((String w) => w[0].toUpperCase()).join();
  }
}
