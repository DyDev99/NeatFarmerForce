import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/synced_table.dart';

/// Photos of farm work. The picture itself is a file named after the id.
@TableIndex(name: 'photos_by_record', columns: <Symbol>{#ownerId, #recordId})
class PhotoRows extends Table with SyncedTable {
  TextColumn get id => text()();
  TextColumn get farmId => text()();
  TextColumn get recordId => text()();
  DateTimeColumn get takenAt => dateTime()();

  /// The picture is on this phone.
  BoolColumn get onPhone => boolean().withDefault(const Constant<bool>(true))();

  /// The picture, not only its row, is on the server.
  BoolColumn get uploaded => boolean().withDefault(const Constant<bool>(false))();
  IntColumn get tries => integer().withDefault(const Constant<int>(0))();
  DateTimeColumn get nextTryAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
