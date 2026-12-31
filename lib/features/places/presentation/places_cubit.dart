import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/places/domain/place.dart';

/// All places, or null until they are read.
class PlacesCubit extends Cubit<PlaceBook?> {
  PlacesCubit(this._repository) : super(null);

  final PlacesRepository _repository;

  Future<void> load() async {
    final PlaceBook book = await _repository.load();
    if (!isClosed) {
      emit(book);
    }
  }
}
