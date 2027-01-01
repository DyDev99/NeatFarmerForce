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

/// Drawing a border: tap corners, move them, add one between, step back, close
/// the line.
class BorderCubit extends Cubit<BorderState> {
  BorderCubit([List<MapPoint> corners = const <MapPoint>[]])
    : super(BorderState(corners: corners, closed: corners.length > 2));

  static const int maxCorners = 40;

  /// What undo goes back to, the newest last.
  final List<BorderState> _before = <BorderState>[];

  void _change(BorderState next) {
    _before.add(state);
    emit(next);
  }

  void addCorner(MapPoint point) {
    if (!state.closed && state.corners.length < maxCorners) {
      _change(BorderState(corners: <MapPoint>[...state.corners, point]));
    }
  }

  /// Puts a new corner between corner [index] and the next one.
  void insertAfter(int index, MapPoint point) {
    if (state.corners.length < maxCorners) {
      _change(
        BorderState(
          closed: state.closed,
          corners: <MapPoint>[...state.corners]..insert(index + 1, point),
        ),
      );
    }
  }

  /// Called once when a finger takes a corner, so that undo puts it back.
  void startMove() => _before.add(state);

  void moveCorner(int index, MapPoint to) => emit(
    BorderState(
      closed: state.closed,
      corners: <MapPoint>[
        for (final (int i, MapPoint p) in state.corners.indexed) i == index ? to : p,
      ],
    ),
  );

  /// Takes back the last step. A border that was there before opens first,
  /// then loses its corners.
  void undo() {
    if (_before.isNotEmpty) {
      emit(_before.removeLast());
    } else if (state.closed) {
      emit(BorderState(corners: state.corners));
    } else if (state.corners.isNotEmpty) {
      emit(BorderState(corners: state.corners.sublist(0, state.corners.length - 1)));
    }
  }

  void startAgain() => _change(const BorderState());

  void join() {
    if (state.canClose) {
      _change(BorderState(corners: state.corners, closed: true));
    }
  }
}
