import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_table.dart';

part 'jobs_dao.g.dart';

@DriftAccessor(tables: <Type>[JobRows])
class JobsDao extends DatabaseAccessor<AppDatabase> with _$JobsDaoMixin {
  JobsDao(super.db);

  Stream<List<JobRow>> watchDay(DateTime day) =>
      (select(jobRows)..where(
            ($JobRowsTable t) => t.day.isBetweenValues(day, day.add(const Duration(hours: 23))),
          ))
          .watch();

  Future<void> add(JobRowsCompanion row) => into(jobRows).insertOnConflictUpdate(row);

  Future<void> setDone(String id, {required bool done}) => (update(
    jobRows,
  )..where(($JobRowsTable t) => t.id.equals(id))).write(JobRowsCompanion(done: Value<bool>(done)));
}
