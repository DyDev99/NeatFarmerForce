import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';

class BorderState extends Equatable {
  const BorderState({this.corners = const <MapPoint>[], this.closed = false});

  final List<MapPoint> corners;

  /// The last corner is joined to the first one.
  final bool closed;

  double get hectares => polygonHectares(corners);
  bool get canClose => corners.length > 2;
  bool get canSave => closed && !sidesCross(corners);

  @override
  List<Object?> get props => <Object?>[corners, closed];
}

/// Drawing a border: tap corners, move them, step back, close the line.
class BorderCubit extends Cubit<BorderState> {
  BorderCubit([List<MapPoint> corners = const <MapPoint>[]])
    : super(BorderState(corners: corners, closed: corners.length > 2));

  static const int maxCorners = 40;

  void addCorner(MapPoint point) {
    if (!state.closed && state.corners.length < maxCorners) {
      emit(BorderState(corners: <MapPoint>[...state.corners, point]));
    }
  }

  void moveCorner(int index, MapPoint to) => emit(
    BorderState(
      closed: state.closed,
      corners: <MapPoint>[
        for (final (int i, MapPoint p) in state.corners.indexed) i == index ? to : p,
      ],
    ),
  );

  /// Opens a closed border first, then takes corners away.
  void undo() {
    if (state.closed) {
      emit(BorderState(corners: state.corners));
    } else if (state.corners.isNotEmpty) {
      emit(BorderState(corners: state.corners.sublist(0, state.corners.length - 1)));
    }
  }

  void startAgain() => emit(const BorderState());

  void join() {
    if (state.canClose) {
      emit(BorderState(corners: state.corners, closed: true));
    }
  }
}
