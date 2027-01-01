import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/synced_table.dart';

/// What the server keeps. The names are those of its tables.
enum SyncEntity { settings, farms, records, jobs, photos }

enum SyncAction { save, remove }

/// Changes that wait for the server, oldest first. A row goes away only when
/// the server has said that it has the change.
@TableIndex(name: 'outbox_by_entity', columns: <Symbol>{#ownerId, #entity, #entityId})
class OutboxRows extends Table {
  /// Also the order of sending.
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ownerId => text().withDefault(const Constant<String>(guestOwner))();
  TextColumn get entity => textEnum<SyncEntity>()();
  TextColumn get entityId => text()();
  TextColumn get action => textEnum<SyncAction>()();

  /// The row as JSON, as it was at [createdAt].
  TextColumn get payload => text()();
  IntColumn get tries => integer().withDefault(const Constant<int>(0))();
  DateTimeColumn get nextTryAt => dateTime().nullable()();

  /// A short code. Never the data of the farmer.
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
