import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/core/utilities/load_status.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';

class WeatherState extends Equatable {
  const WeatherState({
    this.needsPlace = false,
    this.main,
    this.reports = const <String, WeatherReport>{},
    this.statuses = const <String, LoadStatus>{},
  });

  /// No village, no farm with a place and no chosen place: the farmer has to
  /// say where.
  final bool needsPlace;
  final MapPoint? main;

  /// By place. The last report stays while a new one loads.
  final Map<String, WeatherReport> reports;
  final Map<String, LoadStatus> statuses;

  /// The weather at home.
  WeatherReport? get report => at(null);
  LoadStatus get status => statusAt(null);

  /// The weather at [place], or at home when that is null.
  WeatherReport? at(MapPoint? place) => switch (place ?? main) {
    final MapPoint p => reports[keyOf(p)],
    null => null,
  };

  /// How the last question for [place] went.
  LoadStatus statusAt(MapPoint? place) => switch (place ?? main) {
    final MapPoint p => statuses[keyOf(p)] ?? LoadStatus.initial,
    null => LoadStatus.initial,
  };

  /// Places within about one kilometre share a forecast.
  static String keyOf(MapPoint p) =>
      '${p.latitude.toStringAsFixed(2)},${p.longitude.toStringAsFixed(2)}';

  WeatherState _with(String key, LoadStatus status, [WeatherReport? report]) => WeatherState(
    needsPlace: needsPlace,
    main: main,
    reports: report == null ? reports : <String, WeatherReport>{...reports, key: report},
    statuses: <String, LoadStatus>{...statuses, key: status},
  );

  @override
  List<Object?> get props => <Object?>[needsPlace, main, reports, statuses];
}

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._repository, {DateTime Function()? now})
    : _now = now ?? AppClock.cambodia,
      super(const WeatherState());

  final WeatherRepository _repository;
  final DateTime Function() _now;
  List<MapPoint> _places = const <MapPoint>[];
  int _turn = 0;

  /// Shows the weather of [places], home first. Asks the service only for what
  /// is missing or older than three hours.
  Future<void> show(List<MapPoint> places) async {
    _places = places;
    final int turn = ++_turn;
    final MapPoint? main = places.firstOrNull ?? await _repository.chosenPlace();
    if (isClosed || turn != _turn) {
      return;
    }
    emit(
      WeatherState(
        needsPlace: main == null,
        main: main,
        reports: state.reports,
        statuses: state.statuses,
      ),
    );
    await Future.wait(<Future<void>>[
      for (final MapEntry<String, MapPoint> e in <String, MapPoint>{
        for (final MapPoint p in <MapPoint>[?main, ...places]) WeatherState.keyOf(p): p,
      }.entries)
        _look(e.key, e.value),
    ]);
  }

  Future<void> _look(String key, MapPoint place) async {
    if (state.statuses[key] == LoadStatus.loading || _isFresh(key)) {
      return;
    }
    emit(state._with(key, LoadStatus.loading));
    // What the phone still knows comes first, so nobody waits for the internet.
    if (!state.reports.containsKey(key)) {
      final WeatherReport? saved = await _repository.saved(place);
      if (isClosed) {
        return;
      }
      if (saved != null) {
        emit(state._with(key, LoadStatus.loading, saved));
        if (_isFresh(key)) {
          emit(state._with(key, LoadStatus.ready));
          return;
        }
      }
    }
    WeatherState next;
    try {
      final WeatherReport report = await _repository.load(place);
      next = state._with(key, LoadStatus.ready, report);
    } on Object catch (error) {
      // Other errors can hold the address, and with it where the farm is.
      debugPrint('Weather: ${error is WeatherProblem ? error : error.runtimeType}');
      next = state._with(key, LoadStatus.failed);
    }
    if (!isClosed) {
      emit(next);
    }
  }

  /// Tries again, or looks for newer weather.
  Future<void> load() => show(_places);

  Future<void> choosePlace(MapPoint place) async {
    await _repository.choosePlace(place);
    await load();
  }

  bool _isFresh(String key) => state.reports[key]?.isFresh(_now()) ?? false;
}
