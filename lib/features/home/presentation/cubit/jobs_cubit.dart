import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';

/// The jobs that the farmer ticked. `FarmCare` counts them like work that is
/// written down.
class JobsCubit extends Cubit<List<JobTick>> {
  JobsCubit(this._repository) : super(const <JobTick>[]);

  final JobsRepository _repository;
  StreamSubscription<List<JobTick>>? _subscription;

  Future<void> start() async {
    await _subscription?.cancel();
    _subscription = _repository.watchTicked().listen(emit, onError: (Object _) {});
  }

  Future<void> tick(FarmTask task) => _repository.set(
    JobTick(farmId: task.farm.id, need: task.need, day: AppClock.now().dayOnly),
    done: true,
  );

  Future<void> untick(JobTick job) => _repository.set(job, done: false);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
