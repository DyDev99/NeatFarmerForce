import 'package:drift/drift.dart';

/// Everyone who signed in on this phone. The id is the owner of the farms.
class AccountRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant<String>(''))();
  TextColumn get email => text().withDefault(const Constant<String>(''))();
  TextColumn get placeCode => text().withDefault(const Constant<String>(''))();

  /// Names of `FarmGuest`, with commas between.
  TextColumn get sharedWith => text().withDefault(const Constant<String>(''))();

  /// The user on the server. Empty until the server knows this person.
  TextColumn get remoteId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
