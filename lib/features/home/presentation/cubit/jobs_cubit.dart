import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/load_status.dart';
import 'package:nff_farmer_app/features/home/domain/farm_job.dart';
import 'package:nff_farmer_app/features/home/domain/jobs_repository.dart';

class JobsState extends Equatable {
  const JobsState({this.status = LoadStatus.initial, this.jobs = const <FarmJob>[]});

  final LoadStatus status;
  final List<FarmJob> jobs;

  int get left => jobs.where((FarmJob j) => !j.done).length;

  @override
  List<Object?> get props => <Object?>[status, jobs];
}

class JobsCubit extends Cubit<JobsState> {
  JobsCubit(this._repository) : super(const JobsState());

  final JobsRepository _repository;
  StreamSubscription<List<FarmJob>>? _subscription;

  Future<void> start() async {
    emit(JobsState(status: LoadStatus.loading, jobs: state.jobs));
    await _subscription?.cancel();
    _subscription = _repository.watchToday().listen(
      (List<FarmJob> jobs) => emit(JobsState(status: LoadStatus.ready, jobs: jobs)),
      onError: (Object _) => emit(JobsState(status: LoadStatus.failed, jobs: state.jobs)),
    );
  }

  Future<void> toggle(FarmJob job) => _repository.setDone(job.id, done: !job.done);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
