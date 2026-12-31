import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/home/data/local/jobs_dao.dart';
import 'package:nff_farmer_app/features/home/domain/farm_job.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';

class LocalJobsRepository implements JobsRepository {
  const LocalJobsRepository(this._dao);

  final JobsDao _dao;

  @override
  Stream<List<FarmJob>> watchToday() => _dao
      .watchDay(AppClock.now().dayOnly)
      .map(
        (List<JobRow> rows) => <FarmJob>[
          for (final JobRow r in rows)
            FarmJob(id: r.id, title: r.title, farmName: r.farmName, when: r.due, done: r.done),
        ],
      );

  @override
  Future<void> setDone(String id, {required bool done}) => _dao.setDone(id, done: done);
}
