import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

/// How a farm is doing. Stored by name: do not rename a value.
enum FarmStatus {
  needsWater('Needs water', isGood: false),
  growingWell('Growing well', isGood: true),
  readySoon('Bunches ready soon', isGood: true),
  justAdded('Just added', isGood: true);

  const FarmStatus(this.label, {required this.isGood});

  final String label;
  final bool isGood;
}

class Farm extends Equatable {
  const Farm({
    required this.id,
    required this.name,
    required this.crop,
    required this.land,
    required this.hectares,
    this.plantedOn,
    this.plants,
    this.plantsWithFruit,
    this.status = FarmStatus.justAdded,
    this.border = const <MapPoint>[],
  });

  final String id;
  final String name;
  final Crop crop;
  final LandKind land;

  /// What the farmer said, or what the border measures.
  final double hectares;
  final DateTime? plantedOn;

  /// Counted for trees and bananas.
  final int? plants;
  final int? plantsWithFruit;
  final FarmStatus status;

  /// Corners in order. Empty until the farmer marks them.
  final List<MapPoint> border;

  bool get hasBorder => border.length > 2;

  /// Days since planting, or null when that is not known.
  int? dayOf(DateTime now) =>
      plantedOn == null ? null : (now.dayOnly.difference(plantedOn!.dayOnly).inHours / 24).round();

  /// Which of the four growth pictures fits now: 0 to 3.
  int stageOn(DateTime now) {
    if (plants != null) {
      return (plantsWithFruit ?? 0) > 0 ? 3 : 1;
    }
    final int? day = dayOf(now);
    final int? all = crop.daysToHarvest;
    if (day == null || all == null) {
      return 0;
    }
    return switch (day / all) {
      < .15 => 0,
      < .45 => 1,
      < .8 => 2,
      _ => 3,
    };
  }

  /// A new border also sets the size, so the two never disagree.
  Farm withBorder(List<MapPoint> corners) =>
      _copy(border: corners, hectares: double.parse(polygonHectares(corners).toStringAsFixed(2)));

  Farm withStatus(FarmStatus value) => _copy(status: value);

  Farm _copy({List<MapPoint>? border, double? hectares, FarmStatus? status}) => Farm(
    id: id,
    name: name,
    crop: crop,
    land: land,
    hectares: hectares ?? this.hectares,
    plantedOn: plantedOn,
    plants: plants,
    plantsWithFruit: plantsWithFruit,
    status: status ?? this.status,
    border: border ?? this.border,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    crop,
    land,
    hectares,
    plantedOn,
    plants,
    plantsWithFruit,
    status,
    border,
  ];
}
