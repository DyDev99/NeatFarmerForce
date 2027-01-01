// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'farms_dao.dart';

// ignore_for_file: type=lint
mixin _$FarmsDaoMixin on DatabaseAccessor<AppDatabase> {
  $FarmRowsTable get farmRows => attachedDatabase.farmRows;
  $BorderPointRowsTable get borderPointRows => attachedDatabase.borderPointRows;
  $RecordRowsTable get recordRows => attachedDatabase.recordRows;
  $JobRowsTable get jobRows => attachedDatabase.jobRows;
  $PhotoRowsTable get photoRows => attachedDatabase.photoRows;
  FarmsDaoManager get managers => FarmsDaoManager(this);
}

class FarmsDaoManager {
  final _$FarmsDaoMixin _db;
  FarmsDaoManager(this._db);
  $$FarmRowsTableTableManager get farmRows =>
      $$FarmRowsTableTableManager(_db.attachedDatabase, _db.farmRows);
  $$BorderPointRowsTableTableManager get borderPointRows =>
      $$BorderPointRowsTableTableManager(_db.attachedDatabase, _db.borderPointRows);
  $$RecordRowsTableTableManager get recordRows =>
      $$RecordRowsTableTableManager(_db.attachedDatabase, _db.recordRows);
  $$JobRowsTableTableManager get jobRows =>
      $$JobRowsTableTableManager(_db.attachedDatabase, _db.jobRows);
  $$PhotoRowsTableTableManager get photoRows =>
      $$PhotoRowsTableTableManager(_db.attachedDatabase, _db.photoRows);
}
