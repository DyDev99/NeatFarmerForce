import 'package:drift/drift.dart';

/// One row for each setting and each line of the account. New ones need no
/// migration.
class SettingsRows extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{name};
}
