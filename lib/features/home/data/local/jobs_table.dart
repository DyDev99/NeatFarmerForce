import 'package:drift/drift.dart';

class JobRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get farmName => text()();
  TextColumn get due => text()();
  DateTimeColumn get day => dateTime()();
  BoolColumn get done => boolean().withDefault(const Constant<bool>(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
