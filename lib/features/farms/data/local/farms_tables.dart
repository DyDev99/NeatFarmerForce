import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

@TableIndex(name: 'farms_by_owner', columns: <Symbol>{#ownerId, #addedAt})
class FarmRows extends Table with SyncedTable {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get crop => textEnum<Crop>()();
  TextColumn get land => textEnum<LandKind>()();
  RealColumn get hectares => real()();
  DateTimeColumn get plantedOn => dateTime().nullable()();
  IntColumn get plants => integer().nullable()();
  IntColumn get plantsWithFruit => integer().nullable()();
  TextColumn get status => textEnum<FarmStatus>()();
  DateTimeColumn get addedAt => dateTime()();

  /// Where the farm is, for the weather. Both or none. A border says more.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// One row for each corner of a border. `x` is the longitude, `y` the latitude.
class BorderPointRows extends Table {
  TextColumn get farmId => text().references(FarmRows, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  RealColumn get x => real()();
  RealColumn get y => real()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{farmId, position};
}
