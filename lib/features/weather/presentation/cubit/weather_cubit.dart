import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/load_status.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

class WeatherState extends Equatable {
  const WeatherState({this.status = LoadStatus.initial, this.report});

  final LoadStatus status;

  /// The last report stays on screen while a new one loads.
  final WeatherReport? report;

  @override
  List<Object?> get props => <Object?>[status, report];
}

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._repository) : super(const WeatherState());

  final WeatherRepository _repository;

  Future<void> load() async {
    emit(WeatherState(status: LoadStatus.loading, report: state.report));
    try {
      final WeatherReport report = await _repository.load();
      if (!isClosed) {
        emit(WeatherState(status: LoadStatus.ready, report: report));
      }
    } on Exception {
      if (!isClosed) {
        emit(WeatherState(status: LoadStatus.failed, report: state.report));
      }
    }
  }
}
