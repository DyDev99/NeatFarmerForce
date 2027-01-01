import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_tables.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

@TableIndex(name: 'records_by_farm', columns: <Symbol>{#farmId, #at})
@TableIndex(name: 'records_by_owner', columns: <Symbol>{#ownerId, #at})
class RecordRows extends Table with SyncedTable {
  TextColumn get id => text()();
  TextColumn get farmId => text().references(FarmRows, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<WorkKind>()();
  IntColumn get amount => integer()();
  DateTimeColumn get at => dateTime()();

  /// Riel, always whole numbers.
  IntColumn get cost => integer().withDefault(const Constant<int>(0))();
  IntColumn get income => integer().withDefault(const Constant<int>(0))();
  TextColumn get title => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
