import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';

part 'jobs_dao.g.dart';

@DriftAccessor(tables: <Type>[JobRows])
class JobsDao extends DatabaseAccessor<AppDatabase> with _$JobsDaoMixin {
  JobsDao(super.db);

  Stream<List<JobRow>> watchTicked() =>
      (select(jobRows)..where(
            ($JobRowsTable t) =>
                t.ownerId.equalsExp(db.settingsDao.ownerNow()) &
                t.deletedAt.isNull() &
                t.done.equals(true) &
                t.farmId.isNotNull() &
                t.need.isNotNull(),
          ))
          .watch();

  /// The tick and the message to the server, or nothing.
  Future<void> save(JobRowsCompanion row) => transaction(() async {
    await into(jobRows).insertOnConflictUpdate(
      row.copyWith(
        ownerId: Value<String>(await db.settingsDao.owner()),
        updatedAt: Value<DateTime>(DateTime.now()),
        syncStatus: const Value<SyncStatus>(SyncStatus.pending),
      ),
    );
    await db.syncDao.enqueue(SyncEntity.jobs, row.id.value);
  });
}
