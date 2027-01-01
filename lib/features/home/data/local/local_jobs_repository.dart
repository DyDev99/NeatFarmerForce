import 'package:drift/drift.dart' show Value;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_dao.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';

class LocalJobsRepository implements JobsRepository {
  const LocalJobsRepository(this._dao);

  final JobsDao _dao;

  @override
  Stream<List<JobTick>> watchTicked() => _dao.watchTicked().map(
    (List<JobRow> rows) => <JobTick>[
      for (final JobRow r in rows) JobTick(farmId: r.farmId!, need: r.need!, day: r.day),
    ],
  );

  @override
  Future<void> set(JobTick job, {required bool done}) {
    final DateTime day = job.day.dayOnly;
    return _dao.save(
      JobRowsCompanion.insert(
        // The same job on two phones is one row.
        id: sameId(<String>[job.farmId, job.need.name, '${day.year}-${day.month}-${day.day}']),
        title: job.need.job,
        farmName: '',
        due: '',
        day: day,
        done: Value<bool>(done),
        farmId: Value<String?>(job.farmId),
        need: Value<FarmNeed?>(job.need),
      ),
    );
  }
}
