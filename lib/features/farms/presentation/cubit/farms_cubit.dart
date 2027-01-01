import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/core/utilities/load_status.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

class FarmsState extends Equatable {
  const FarmsState({this.status = LoadStatus.initial, this.farms = const <Farm>[]});

  final LoadStatus status;
  final List<Farm> farms;

  double get hectares => farms.fold<double>(0, (double sum, Farm f) => sum + f.hectares);

  Farm? byId(String? id) {
    for (final Farm farm in farms) {
      if (farm.id == id) {
        return farm;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => <Object?>[status, farms];
}

/// When a new farm was planted, as the farmer says it.
enum PlantedWhen {
  thisWeek('This week'),
  thisMonth('This month'),
  earlier('Earlier'),
  notYet('Not yet');

  const PlantedWhen(this.label);

  final String label;

  /// A first guess. The farmer can correct it with the first record.
  DateTime? dateFrom(DateTime now) => switch (this) {
    thisWeek => now.subtract(const Duration(days: 3)),
    thisMonth => now.subtract(const Duration(days: 15)),
    earlier => now.subtract(const Duration(days: 45)),
    notYet => null,
  };
}

/// The farms of this phone. Shared by the home page, the farm pages, the map
/// and the record form.
class FarmsCubit extends Cubit<FarmsState> {
  FarmsCubit(this._repository) : super(const FarmsState());

  final FarmsRepository _repository;
  StreamSubscription<List<Farm>>? _subscription;

  Future<void> start() async {
    emit(FarmsState(status: LoadStatus.loading, farms: state.farms));
    await _subscription?.cancel();
    _subscription = _repository.watchAll().listen(
      (List<Farm> farms) => emit(FarmsState(status: LoadStatus.ready, farms: farms)),
      onError: (Object _) => emit(FarmsState(status: LoadStatus.failed, farms: state.farms)),
    );
  }

  /// Returns the new farm.
  Future<Farm> add({
    required String name,
    required Crop crop,
    required LandKind land,
    required double hectares,
    required PlantedWhen planted,
    List<MapPoint> border = const <MapPoint>[],
  }) async {
    final DateTime now = AppClock.now();
    final Farm farm = Farm(
      id: newId(),
      name: name.trim(),
      crop: crop,
      land: land,
      hectares: hectares,
      plantedOn: planted.dateFrom(now),
      border: border,
    );
    await _repository.save(farm);
    return farm;
  }

  Future<void> saveBorder(Farm farm, List<MapPoint> corners) =>
      _repository.save(farm.withBorder(corners));

  Future<void> savePosition(Farm farm, MapPoint place) =>
      _repository.save(farm.withPosition(place));

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
