import 'package:drift/drift.dart';

/// The last answer of the weather service for each place.
class WeatherRows extends Table {
  TextColumn get place => text()();
  TextColumn get answer => text()();
  DateTimeColumn get loadedAt => dateTime()();

  /// The weekly outlook, which is asked for once a day.
  TextColumn get outlook => text().nullable()();
  DateTimeColumn get outlookAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{place};
}
