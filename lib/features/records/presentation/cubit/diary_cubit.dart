import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/load_status.dart';
import 'package:nff_farmer_app/features/records/domain/records_repository.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

class DiaryState extends Equatable {
  const DiaryState({this.status = LoadStatus.initial, this.records = const <WorkRecord>[]});

  final LoadStatus status;

  /// Newest first.
  final List<WorkRecord> records;

  List<WorkRecord> ofFarm(String farmId) =>
      records.where((WorkRecord r) => r.farmId == farmId).toList();

  @override
  List<Object?> get props => <Object?>[status, records];
}

/// All written work. Farm pages, money and analysis read from here, so one
/// new record changes all of them.
class DiaryCubit extends Cubit<DiaryState> {
  DiaryCubit(this._repository) : super(const DiaryState());

  final RecordsRepository _repository;
  StreamSubscription<List<WorkRecord>>? _subscription;

  Future<void> start() async {
    emit(DiaryState(status: LoadStatus.loading, records: state.records));
    await _subscription?.cancel();
    _subscription = _repository.watchAll().listen(
      (List<WorkRecord> all) => emit(DiaryState(status: LoadStatus.ready, records: all)),
      onError: (Object _) => emit(DiaryState(status: LoadStatus.failed, records: state.records)),
    );
  }

  Future<void> add(WorkRecord record) => _repository.add(record);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
