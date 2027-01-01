import 'package:drift/drift.dart';

/// What the sync remembers: how far it has read, and when it was last done.
/// Apart from the settings, so that a sync does not wake every page.
class SyncNotes extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{name};
}
