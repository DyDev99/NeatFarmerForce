import 'package:nff_farmer_app/core/flutter_ui.dart';
import 'package:nff_farmer_app/core/localization/app_language.dart';
import 'package:nff_farmer_app/core/localization/language_scope.dart';

/// Translates a text whose values may hold a [DateTime], which becomes the
/// weekday. For code without a [BuildContext].
String translateWords(AppLanguage language, (String text, Map<String, Object> values) words) =>
    translate(language, words.$1, <String, Object>{
      for (final MapEntry<String, Object> v in words.$2.entries)
        v.key: switch (v.value) {
          final DateTime day => translate(language, DateWords._days[day.weekday - 1]),
          final Object other => other,
        },
    });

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

  /// `Nov`. Khmer and Chinese month names are short already and stay whole.
  String monthShort(int month) {
    final String english = _months[month - 1];
    final String translated = tr(english);
    return translated == english ? english.substring(0, 3) : translated;
  }

  /// `31 December`
  String dayAndMonth(DateTime d) =>
      tr('{day} {month}', <String, Object>{'day': d.day, 'month': monthName(d.month)});

  /// The same as [translateWords], in the language of the page.
  String words((String text, Map<String, Object> values) words) =>
      translateWords(LanguageScope.of(this), words);

  /// `Mon`, for the head of a calendar. Khmer and Chinese have short names.
  String weekdayShort(int weekday) => tr(_days[weekday - 1].substring(0, 3));

  String weekday(DateTime d) => tr(_days[d.weekday - 1]);

  /// `Wednesday, 6 January`
  String longDate(DateTime d) => tr('{weekday}, {day} {month}', <String, Object>{
    'weekday': weekday(d),
    'day': d.day,
    'month': monthName(d.month),
  });
}
