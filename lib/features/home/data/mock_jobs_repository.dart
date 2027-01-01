import 'dart:async';

import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';

/// Ticks in memory, for tests and the browser.
class MockJobsRepository implements JobsRepository {
  final Set<JobTick> _ticks = <JobTick>{};
  final StreamController<List<JobTick>> _changes = StreamController<List<JobTick>>.broadcast();

  @override
  Stream<List<JobTick>> watchTicked() async* {
    yield _ticks.toList();
    yield* _changes.stream;
  }

  @override
  Future<void> set(JobTick job, {required bool done}) async {
    done ? _ticks.add(job) : _ticks.remove(job);
    _changes.add(_ticks.toList());
  }
}
