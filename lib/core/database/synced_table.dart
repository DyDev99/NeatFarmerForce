import 'package:drift/drift.dart';

/// How far a row is on its way to the server.
enum SyncStatus { pending, synced, failed }

/// The owner of everything that was made before signing in.
const String guestOwner = 'guest';

/// Columns of every table that is also kept on the server.
mixin SyncedTable on Table {
  /// An account of this phone, or [guestOwner].
  TextColumn get ownerId => text().withDefault(const Constant<String>(guestOwner))();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(Constant<DateTime>(DateTime.fromMillisecondsSinceEpoch(0)))();

  /// Set instead of removing the row, so that other phones hear about it.
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus =>
      textEnum<SyncStatus>().withDefault(Constant<String>(SyncStatus.pending.name))();
}
