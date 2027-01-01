import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';

/// Jobs that the farmer ticked. Which jobs there are is worked out by
/// `FarmCare` and is not stored.
@TableIndex(name: 'jobs_by_owner', columns: <Symbol>{#ownerId, #day})
class JobRows extends Table with SyncedTable {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get farmName => text()();
  TextColumn get due => text()();
  DateTimeColumn get day => dateTime()();
  BoolColumn get done => boolean().withDefault(const Constant<bool>(false))();

  /// Empty for jobs of version 1, which are kept but not shown.
  TextColumn get farmId => text().nullable()();
  TextColumn get need => textEnum<FarmNeed>().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
