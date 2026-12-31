import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';

class WalkState extends Equatable {
  const WalkState({
    this.corners = const <MapPoint>[],
    this.here,
    this.problem,
    this.isFinished = false,
  });

  final List<MapPoint> corners;

  /// Where the farmer stands now. Null until the phone knows.
  final LocationFix? here;
  final LocationProblem? problem;
  final bool isFinished;

  bool get canFinish => corners.length > 2;

  /// The same corner twice would spoil the border.
  bool get canMark =>
      here != null &&
      problem == null &&
      (corners.isEmpty || corners.last.distanceTo(here!.point) >= WalkCubit.minStep);

  bool get canSave => isFinished && !sidesCross(corners);

  double get hectares => polygonHectares(corners);

  /// Metres from the first corner along the others to here.
  double get walked {
    final List<MapPoint> line = <MapPoint>[
      ...corners,
      if (corners.isNotEmpty && here != null) here!.point,
    ];
    double sum = 0;
    for (int i = 1; i < line.length; i++) {
      sum += line[i - 1].distanceTo(line[i]);
    }
    return sum;
  }

  WalkState _with({List<MapPoint>? corners, LocationFix? here, bool? isFinished}) => WalkState(
    corners: corners ?? this.corners,
    here: here ?? this.here,
    isFinished: isFinished ?? this.isFinished,
  );

  @override
  List<Object?> get props => <Object?>[corners, here, problem, isFinished];
}

/// Walking round the land with GPS. The farmer marks each corner.
class WalkCubit extends Cubit<WalkState> {
  WalkCubit(this._location) : super(const WalkState());

  /// Metres between two corners.
  static const double minStep = 2;

  final PhoneLocation _location;
  StreamSubscription<LocationFix>? _steps;

  /// Also used to try again after a problem. Marked corners stay.
  void start() {
    _steps?.cancel();
    emit(state._with());
    _steps = _location.watch().listen(
      (LocationFix fix) => emit(state._with(here: fix)),
      onError: (Object e) => emit(
        WalkState(
          corners: state.corners,
          here: state.here,
          problem: e is LocationProblem ? e : LocationProblem.notFound,
        ),
      ),
    );
  }

  void markCorner() {
    if (state.canMark && !state.isFinished) {
      emit(state._with(corners: <MapPoint>[...state.corners, state.here!.point]));
    }
  }

  void undo() {
    if (state.isFinished) {
      emit(state._with(isFinished: false));
    } else if (state.corners.isNotEmpty) {
      emit(state._with(corners: state.corners.sublist(0, state.corners.length - 1)));
    }
  }

  void finish() {
    if (state.canFinish) {
      emit(state._with(isFinished: true));
    }
  }

  @override
  Future<void> close() async {
    await _steps?.cancel();
    return super.close();
  }
}
