// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jobs_dao.dart';

// ignore_for_file: type=lint
mixin _$JobsDaoMixin on DatabaseAccessor<AppDatabase> {
  $JobRowsTable get jobRows => attachedDatabase.jobRows;
  JobsDaoManager get managers => JobsDaoManager(this);
}

class JobsDaoManager {
  final _$JobsDaoMixin _db;
  JobsDaoManager(this._db);
  $$JobRowsTableTableManager get jobRows =>
      $$JobRowsTableTableManager(_db.attachedDatabase, _db.jobRows);
}
