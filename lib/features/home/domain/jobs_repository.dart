import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';

abstract interface class JobsRepository {
  /// Every tick, on all days. Emits again after every change.
  Stream<List<JobTick>> watchTicked();

  Future<void> set(JobTick job, {required bool done});
}
