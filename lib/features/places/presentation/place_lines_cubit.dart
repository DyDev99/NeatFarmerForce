import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/domain/place_lines.dart';

class PlaceLinesState extends Equatable {
  const PlaceLinesState({this.shown = false, this.lines});

  final bool shown;

  /// Null until they are read.
  final PlaceLines? lines;

  @override
  List<Object?> get props => <Object?>[shown, lines];
}

/// Shows or hides the province and district lines of a map. They are read only
/// when a farmer wants them.
class PlaceLinesCubit extends Cubit<PlaceLinesState> {
  PlaceLinesCubit(this._repository) : super(const PlaceLinesState());

  final PlacesRepository _repository;

  Future<void> toggle() async {
    emit(PlaceLinesState(shown: !state.shown, lines: state.lines));
    if (state.shown && state.lines == null) {
      try {
        final PlaceLines lines = await _repository.lines();
        if (!isClosed) {
          emit(PlaceLinesState(shown: state.shown, lines: lines));
        }
      } on Object {
        if (!isClosed) {
          emit(const PlaceLinesState());
        }
      }
    }
  }
}
