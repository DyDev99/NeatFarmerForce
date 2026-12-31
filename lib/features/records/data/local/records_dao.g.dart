// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'records_dao.dart';

// ignore_for_file: type=lint
mixin _$RecordsDaoMixin on DatabaseAccessor<AppDatabase> {
  $FarmRowsTable get farmRows => attachedDatabase.farmRows;
  $RecordRowsTable get recordRows => attachedDatabase.recordRows;
  RecordsDaoManager get managers => RecordsDaoManager(this);
}

class RecordsDaoManager {
  final _$RecordsDaoMixin _db;
  RecordsDaoManager(this._db);
  $$FarmRowsTableTableManager get farmRows =>
      $$FarmRowsTableTableManager(_db.attachedDatabase, _db.farmRows);
  $$RecordRowsTableTableManager get recordRows =>
      $$RecordRowsTableTableManager(_db.attachedDatabase, _db.recordRows);
}
