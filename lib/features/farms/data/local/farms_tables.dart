import 'package:drift/drift.dart';

import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

class FarmRows extends Table {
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
