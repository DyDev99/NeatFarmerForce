import 'package:drift/drift.dart' show Value;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/records/data/local/records_dao.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

class LocalRecordsRepository implements RecordsRepository {
  const LocalRecordsRepository(this._dao);

  final RecordsDao _dao;

  @override
  Stream<List<WorkRecord>> watchAll() => _dao.watchNewestFirst().map(
    (List<RecordRow> rows) => <WorkRecord>[
      for (final RecordRow r in rows)
        WorkRecord(
          id: r.id,
          farmId: r.farmId,
          kind: r.kind,
          amount: r.amount,
          at: r.at,
          cost: r.cost,
          income: r.income,
          title: r.title,
        ),
    ],
  );

  @override
  Future<void> add(WorkRecord r) => _dao.add(
    RecordRowsCompanion.insert(
      id: r.id,
      farmId: r.farmId,
      kind: r.kind,
      amount: r.amount,
      at: r.at,
      cost: Value<int>(r.cost),
      income: Value<int>(r.income),
      title: Value<String?>(r.title),
    ),
  );
}
