import 'package:nff_farmer_app/core/flutter_ui.dart';
import 'package:nff_farmer_app/core/localization/language_scope.dart';

/// Dates and money in the chosen language.
extension DateWords on BuildContext {
  static const List<String> _days = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String monthName(int month) => tr(_months[month - 1]);

  /// `Nov`. Khmer month names are short already and stay whole.
  String monthShort(int month) {
    final String english = _months[month - 1];
    final String translated = tr(english);
    return translated == english ? english.substring(0, 3) : translated;
  }

  /// `31 December`
  String dayAndMonth(DateTime d) =>
      tr('{day} {month}', <String, Object>{'day': d.day, 'month': monthName(d.month)});

  /// `Wednesday, 6 January`
  String longDate(DateTime d) => tr('{weekday}, {day} {month}', <String, Object>{
    'weekday': tr(_days[d.weekday - 1]),
    'day': d.day,
    'month': monthName(d.month),
  });
}
