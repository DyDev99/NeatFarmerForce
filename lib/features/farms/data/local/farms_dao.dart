import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_tables.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_table.dart';
import 'package:nff_farmer_app/features/photos/data/local/photos_table.dart';
import 'package:nff_farmer_app/features/records/data/local/records_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';

part 'farms_dao.g.dart';

@DriftAccessor(tables: <Type>[FarmRows, BorderPointRows, RecordRows, JobRows, PhotoRows])
class FarmsDao extends DatabaseAccessor<AppDatabase> with _$FarmsDaoMixin {
  FarmsDao(super.db);

  /// Each farm of the person who uses the app now, with its corners in order.
  Stream<List<(FarmRow, List<BorderPointRow>)>> watchAll() {
    final JoinedSelectStatement<HasResultSet, Object?> query =
        select(farmRows).join(<Join<HasResultSet, Object?>>[
            leftOuterJoin(borderPointRows, borderPointRows.farmId.equalsExp(farmRows.id)),
          ])
          ..where(
            farmRows.ownerId.equalsExp(db.settingsDao.ownerNow()) & farmRows.deletedAt.isNull(),
          )
          ..orderBy(<OrderingTerm>[
            OrderingTerm.asc(farmRows.addedAt),
            OrderingTerm.asc(farmRows.id),
            OrderingTerm.asc(borderPointRows.position),
          ]);
    return query.watch().map((List<TypedResult> rows) {
      final Map<String, (FarmRow, List<BorderPointRow>)> farms =
          <String, (FarmRow, List<BorderPointRow>)>{};
      for (final TypedResult row in rows) {
        final FarmRow farm = row.readTable(farmRows);
        final BorderPointRow? point = row.readTableOrNull(borderPointRows);
        final (FarmRow, List<BorderPointRow>) entry = farms.putIfAbsent(
          farm.id,
          () => (farm, <BorderPointRow>[]),
        );
        if (point != null) {
          entry.$2.add(point);
        }
      }
      return farms.values.toList();
    });
  }

  /// Hides the farm with its diary, and tells the server later.
  Future<void> remove(String id) => transaction(() async {
    final String owner = await db.settingsDao.owner();
    final Value<DateTime?> now = Value<DateTime?>(DateTime.now());
    final int found =
        await (update(farmRows)..where(
              ($FarmRowsTable t) =>
                  t.id.equals(id) & t.ownerId.equals(owner) & t.deletedAt.isNull(),
            ))
            .write(
              FarmRowsCompanion(
                deletedAt: now,
                updatedAt: Value<DateTime>(now.value!),
                syncStatus: const Value<SyncStatus>(SyncStatus.pending),
              ),
            );
    if (found == 0) {
      return;
    }
    await hideChildren(id, now.value!);
    await db.syncDao.enqueue(SyncEntity.farms, id, action: SyncAction.remove);
  });

  /// The server does the same for the diary of a farm that goes away.
  Future<void> hideChildren(String farmId, DateTime at) async {
    final Value<DateTime?> when = Value<DateTime?>(at);
    await (update(recordRows)
          ..where(($RecordRowsTable t) => t.farmId.equals(farmId) & t.deletedAt.isNull()))
        .write(RecordRowsCompanion(deletedAt: when));
    await (update(jobRows)
          ..where(($JobRowsTable t) => t.farmId.equals(farmId) & t.deletedAt.isNull()))
        .write(JobRowsCompanion(deletedAt: when));
    await (update(photoRows)
          ..where(($PhotoRowsTable t) => t.farmId.equals(farmId) & t.deletedAt.isNull()))
        .write(PhotoRowsCompanion(deletedAt: when));
  }

  /// The farm came back, and with it what went away at the same moment.
  Future<void> showChildren(String farmId, DateTime at) async {
    const Value<DateTime?> back = Value<DateTime?>(null);
    await (update(recordRows)
          ..where(($RecordRowsTable t) => t.farmId.equals(farmId) & t.deletedAt.equals(at)))
        .write(const RecordRowsCompanion(deletedAt: back));
    await (update(jobRows)
          ..where(($JobRowsTable t) => t.farmId.equals(farmId) & t.deletedAt.equals(at)))
        .write(const JobRowsCompanion(deletedAt: back));
    await (update(photoRows)
          ..where(($PhotoRowsTable t) => t.farmId.equals(farmId) & t.deletedAt.equals(at)))
        .write(const PhotoRowsCompanion(deletedAt: back));
  }

  /// Removes a farm that never was the farmer's, without telling the server.
  Future<void> erase(String id) => transaction(() async {
    final List<String> records =
        await (selectOnly(recordRows)
              ..addColumns(<Expression<Object>>[recordRows.id])
              ..where(recordRows.farmId.equals(id)))
            .map((TypedResult r) => r.read(recordRows.id)!)
            .get();
    await db.syncDao.forget(SyncEntity.records, records);
    await db.syncDao.forget(SyncEntity.farms, <String>[id]);
    // Its border and diary go with it.
    await (delete(farmRows)..where(($FarmRowsTable t) => t.id.equals(id))).go();
  });

  /// Writes a farm, its border and the message to the server together, or
  /// not at all.
  Future<void> save(FarmRowsCompanion farm, List<BorderPointRowsCompanion> border) =>
      transaction(() async {
        final FarmRowsCompanion mine = farm.copyWith(
          ownerId: Value<String>(await db.settingsDao.owner()),
          updatedAt: Value<DateTime>(DateTime.now()),
          syncStatus: const Value<SyncStatus>(SyncStatus.pending),
        );
        await write(mine, border);
        await db.syncDao.enqueue(SyncEntity.farms, farm.id.value);
      });

  /// Only the phone. For rows that come from the server.
  Future<void> write(FarmRowsCompanion farm, List<BorderPointRowsCompanion> border) async {
    await into(farmRows).insert(
      farm,
      onConflict: DoUpdate<$FarmRowsTable, FarmRow>(
        // The day a farm was added never changes, and neither does its owner.
        (_) => farm.copyWith(
          addedAt: const Value<DateTime>.absent(),
          ownerId: const Value<String>.absent(),
        ),
      ),
    );
    await (delete(
      borderPointRows,
    )..where(($BorderPointRowsTable t) => t.farmId.equals(farm.id.value))).go();
    await batch((Batch b) => b.insertAll(borderPointRows, border));
  }
}
