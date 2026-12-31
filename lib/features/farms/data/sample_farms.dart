import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

/// Corners that match the sample picture `assets/images/aerial.jpg`.
abstract final class SampleBorders {
  /// The top left corner of the picture, laid on rice land in Takeo.
  static const MapPoint origin = MapPoint(10.9700, 104.8050);

  /// Metres from [origin].
  static MapPoint _at(double east, double south) => origin.moved(east: east, south: south);

  static final List<MapPoint> rice = <MapPoint>[
    _at(111.7, 89.7),
    _at(210.1, 98.3),
    _at(205.2, 179.3),
    _at(106, 169.7),
  ];
  static final List<MapPoint> corn = <MapPoint>[
    _at(277.9, 92.6),
    _at(352.3, 84.8),
    _at(360.1, 149.4),
    _at(283.8, 159.2),
  ];
  static final List<MapPoint> banana = <MapPoint>[
    _at(284.8, 180.7),
    _at(337.4, 175.8),
    _at(344.2, 231.3),
    _at(290.7, 237.1),
  ];
}

/// The three farms of the design.
List<Farm> sampleFarms() => <Farm>[
  Farm(
    id: 'canal',
    name: 'Canal field',
    crop: Crop.rice,
    land: LandKind.low,
    hectares: .8,
    plantedOn: DateTime(2026, 12),
    status: FarmStatus.needsWater,
    border: SampleBorders.rice,
  ),
  Farm(
    id: 'road',
    name: 'Road field',
    crop: Crop.corn,
    land: LandKind.red,
    hectares: .5,
    plantedOn: DateTime(2026, 11, 9),
    status: FarmStatus.growingWell,
    border: SampleBorders.corn,
  ),
  Farm(
    id: 'banana',
    name: 'Banana garden',
    crop: Crop.banana,
    land: LandKind.river,
    hectares: .3,
    plants: 40,
    plantsWithFruit: 12,
    status: FarmStatus.readySoon,
    border: SampleBorders.banana,
  ),
];
