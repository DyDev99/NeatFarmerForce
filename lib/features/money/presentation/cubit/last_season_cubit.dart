import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/money/domain/season_report.dart';

/// The last finished season, or null when there is none.
class LastSeasonCubit extends Cubit<SeasonReport?> {
  LastSeasonCubit(this._repository) : super(null);

  final SeasonsRepository _repository;

  Future<void> load() async {
    final SeasonReport? report = await _repository.lastSeason();
    if (!isClosed) {
      emit(report);
    }
  }
}
