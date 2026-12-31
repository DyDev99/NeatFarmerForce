// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'farms_dao.dart';

// ignore_for_file: type=lint
mixin _$FarmsDaoMixin on DatabaseAccessor<AppDatabase> {
  $FarmRowsTable get farmRows => attachedDatabase.farmRows;
  $BorderPointRowsTable get borderPointRows => attachedDatabase.borderPointRows;
  FarmsDaoManager get managers => FarmsDaoManager(this);
}

class FarmsDaoManager {
  final _$FarmsDaoMixin _db;
  FarmsDaoManager(this._db);
  $$FarmRowsTableTableManager get farmRows =>
      $$FarmRowsTableTableManager(_db.attachedDatabase, _db.farmRows);
  $$BorderPointRowsTableTableManager get borderPointRows =>
      $$BorderPointRowsTableTableManager(_db.attachedDatabase, _db.borderPointRows);
}
