// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_dao.dart';

// ignore_for_file: type=lint
mixin _$SyncDaoMixin on DatabaseAccessor<AppDatabase> {
  $OutboxRowsTable get outboxRows => attachedDatabase.outboxRows;
  $AccountRowsTable get accountRows => attachedDatabase.accountRows;
  $SettingsRowsTable get settingsRows => attachedDatabase.settingsRows;
  $FarmRowsTable get farmRows => attachedDatabase.farmRows;
  $BorderPointRowsTable get borderPointRows => attachedDatabase.borderPointRows;
  $RecordRowsTable get recordRows => attachedDatabase.recordRows;
  $JobRowsTable get jobRows => attachedDatabase.jobRows;
  $PhotoRowsTable get photoRows => attachedDatabase.photoRows;
  $SyncNotesTable get syncNotes => attachedDatabase.syncNotes;
  SyncDaoManager get managers => SyncDaoManager(this);
}

class SyncDaoManager {
  final _$SyncDaoMixin _db;
  SyncDaoManager(this._db);
  $$OutboxRowsTableTableManager get outboxRows =>
      $$OutboxRowsTableTableManager(_db.attachedDatabase, _db.outboxRows);
  $$AccountRowsTableTableManager get accountRows =>
      $$AccountRowsTableTableManager(_db.attachedDatabase, _db.accountRows);
  $$SettingsRowsTableTableManager get settingsRows =>
      $$SettingsRowsTableTableManager(_db.attachedDatabase, _db.settingsRows);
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
  $$SyncNotesTableTableManager get syncNotes =>
      $$SyncNotesTableTableManager(_db.attachedDatabase, _db.syncNotes);
}
