import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/records/data/local/records_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';

part 'records_dao.g.dart';

@DriftAccessor(tables: <Type>[RecordRows])
class RecordsDao extends DatabaseAccessor<AppDatabase> with _$RecordsDaoMixin {
  RecordsDao(super.db);

  Stream<List<RecordRow>> watchNewestFirst() =>
      (select(recordRows)
            ..where(
              ($RecordRowsTable t) =>
                  t.ownerId.equalsExp(db.settingsDao.ownerNow()) & t.deletedAt.isNull(),
            )
            ..orderBy(<OrderClauseGenerator<$RecordRowsTable>>[
              ($RecordRowsTable t) => OrderingTerm.desc(t.at),
            ]))
          .watch();

  /// The record and the message to the server, or nothing.
  Future<void> add(RecordRowsCompanion row) => transaction(() async {
    await into(recordRows).insert(
      row.copyWith(
        ownerId: Value<String>(await db.settingsDao.owner()),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
    await db.syncDao.enqueue(SyncEntity.records, row.id.value);
  });
}
