import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_dao.dart';

/// Settings in SQLite. An unknown or missing value falls back to the default,
/// so an old database never breaks a new version.
class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<AppSettings> load() async {
    final Map<String, String> v = await _db.settingsDao.readAll();
    const AppSettings usual = AppSettings();
    final String? reminders = v['reminders'];
    return AppSettings(
      look: AppLook.values.asNameMap()[v['look']] ?? usual.look,
      letterSize: LetterSize.values.asNameMap()[v['letterSize']] ?? usual.letterSize,
      language: AppLanguage.values.asNameMap()[v['language']] ?? usual.language,
      voice: AppLanguage.values.asNameMap()[v['voice']] ?? usual.voice,
      reminderTime: ReminderTime.values.asNameMap()[v['reminderTime']] ?? usual.reminderTime,
      photosOnWifiOnly: v['photosOnWifiOnly'] != 'false',
      reminders: reminders == null
          ? usual.reminders
          : <ReminderKind>{
              for (final ReminderKind k in ReminderKind.values)
                if (reminders.split(',').contains(k.name)) k,
            },
    );
  }

  @override
  Future<void> save(AppSettings s) => _db.transaction(() async {
    await _db.settingsDao.writeAll(<String, String>{
      'look': s.look.name,
      'letterSize': s.letterSize.name,
      'language': s.language.name,
      'voice': s.voice.name,
      'reminderTime': s.reminderTime.name,
      'reminders': s.reminders.map((ReminderKind k) => k.name).join(','),
      'photosOnWifiOnly': '${s.photosOnWifiOnly}',
    });
    await _db.syncDao.enqueue(SyncEntity.settings, SyncDao.appSettings);
  });
}
