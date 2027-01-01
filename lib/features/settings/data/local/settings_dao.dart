import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_table.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: <Type>[SettingsRows])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  static const String _owner = 'owner.current';

  Future<Map<String, String>> readAll() async {
    final List<SettingsRow> rows = await select(settingsRows).get();
    return <String, String>{for (final SettingsRow row in rows) row.name: row.value};
  }

  Future<String?> read(String name) async => (await (select(
    settingsRows,
  )..where(($SettingsRowsTable t) => t.name.equals(name))).getSingleOrNull())?.value;

  Future<void> writeAll(Map<String, String> values) => batch((Batch b) {
    b.insertAllOnConflictUpdate(settingsRows, <SettingsRowsCompanion>[
      for (final MapEntry<String, String> e in values.entries)
        SettingsRowsCompanion.insert(name: e.key, value: e.value),
    ]);
  });

  Future<void> forget(Iterable<String> names) =>
      (delete(settingsRows)..where(($SettingsRowsTable t) => t.name.isIn(names))).go();

  /// Whose farms the app shows now: an account id, or [guestOwner].
  Future<String> owner() async => await read(_owner) ?? guestOwner;

  Future<void> setOwner(String id) => writeAll(<String, String>{_owner: id});

  /// The same inside a query. A query that uses it runs again when another
  /// person signs in, so no page can show the farms of someone else.
  Expression<String> ownerNow() => coalesce(<Expression<String>>[
    subqueryExpression<String>(
      selectOnly(settingsRows)
        ..addColumns(<Expression<Object>>[settingsRows.value])
        ..where(settingsRows.name.equals(_owner)),
    ),
    const Constant<String>(guestOwner),
  ]);
}
