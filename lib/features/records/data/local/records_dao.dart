import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/records/data/local/records_table.dart';

part 'records_dao.g.dart';

@DriftAccessor(tables: <Type>[RecordRows])
class RecordsDao extends DatabaseAccessor<AppDatabase> with _$RecordsDaoMixin {
  RecordsDao(super.db);

  Stream<List<RecordRow>> watchNewestFirst() =>
      (select(recordRows)..orderBy(<OrderClauseGenerator<$RecordRowsTable>>[
            ($RecordRowsTable t) => OrderingTerm.desc(t.at),
          ]))
          .watch();

  Future<void> add(RecordRowsCompanion row) => into(recordRows).insert(row);
}
