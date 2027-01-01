import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/settings/data/local/local_settings_repository.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('settings start with the usual values and come back as saved', () async {
    final LocalSettingsRepository settings = LocalSettingsRepository(db);
    expect(await settings.load(), const AppSettings());

    const AppSettings mine = AppSettings(
      look: AppLook.strongSun,
      letterSize: LetterSize.large,
      language: AppLanguage.khmer,
      reminders: <ReminderKind>{},
      photosOnWifiOnly: false,
    );
    await settings.save(mine);
    expect(await settings.load(), mine);
  });
}
