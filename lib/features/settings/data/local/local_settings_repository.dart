import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';

/// Settings in SQLite. An unknown or missing value falls back to the default,
/// so an old database never breaks a new version.
class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository(this._dao);

  final SettingsDao _dao;

  @override
  Future<AppSettings> load() async {
    final Map<String, String> v = await _dao.readAll();
    const AppSettings usual = AppSettings();
    final String? reminders = v['reminders'];
    return AppSettings(
      look: AppLook.values.asNameMap()[v['look']] ?? usual.look,
      letterSize: LetterSize.values.asNameMap()[v['letterSize']] ?? usual.letterSize,
      language: AppLanguage.values.asNameMap()[v['language']] ?? usual.language,
      voice: AppLanguage.values.asNameMap()[v['voice']] ?? usual.voice,
      reminderTime: ReminderTime.values.asNameMap()[v['reminderTime']] ?? usual.reminderTime,
      reminders: reminders == null
          ? usual.reminders
          : <ReminderKind>{
              for (final ReminderKind k in ReminderKind.values)
                if (reminders.split(',').contains(k.name)) k,
            },
    );
  }

  @override
  Future<void> save(AppSettings s) => _dao.writeAll(<String, String>{
    'look': s.look.name,
    'letterSize': s.letterSize.name,
    'language': s.language.name,
    'voice': s.voice.name,
    'reminderTime': s.reminderTime.name,
    'reminders': s.reminders.map((ReminderKind k) => k.name).join(','),
  });
}
