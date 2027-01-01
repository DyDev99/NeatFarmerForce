import 'package:nff_farmer_app/core/flutter_ui.dart';
import 'package:nff_farmer_app/core/localization/app_language.dart';
import 'package:nff_farmer_app/core/localization/strings_km.dart';
import 'package:nff_farmer_app/core/localization/strings_zh.dart';

/// Gives the chosen language to every widget below it.
class LanguageScope extends InheritedWidget {
  const LanguageScope({required this.language, required super.child, super.key});

  final AppLanguage language;

  static AppLanguage of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()?.language ?? AppLanguage.english;

  @override
  bool updateShouldNotify(LanguageScope oldWidget) => language != oldWidget.language;
}

/// Translation by English text.
///
/// `context.tr('{n} farms', {'n': 3})` looks the English text up in the chosen
/// language and falls back to English, so a missing line never breaks a page.
extension Translate on BuildContext {
  String tr(String english, [Map<String, Object> values = const <String, Object>{}]) =>
      translate(LanguageScope.of(this), english, values);
}

Map<String, String> _table(AppLanguage language) => switch (language) {
  AppLanguage.khmer => stringsKm,
  AppLanguage.chinese => stringsZh,
  AppLanguage.english => const <String, String>{},
};

/// The same as [Translate.tr] for code without a [BuildContext].
String translate(
  AppLanguage language,
  String english, [
  Map<String, Object> values = const <String, Object>{},
]) {
  String text = _table(language)[english] ?? english;
  for (final MapEntry<String, Object> v in values.entries) {
    text = text.replaceAll('{${v.key}}', '${v.value}');
  }
  return text;
}
