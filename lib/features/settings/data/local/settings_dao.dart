import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_table.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: <Type>[SettingsRows])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<Map<String, String>> readAll() async {
    final List<SettingsRow> rows = await select(settingsRows).get();
    return <String, String>{for (final SettingsRow row in rows) row.name: row.value};
  }

  Future<void> writeAll(Map<String, String> values) => batch((Batch b) {
    b.insertAllOnConflictUpdate(settingsRows, <SettingsRowsCompanion>[
      for (final MapEntry<String, String> e in values.entries)
        SettingsRowsCompanion.insert(name: e.key, value: e.value),
    ]);
  });
}
