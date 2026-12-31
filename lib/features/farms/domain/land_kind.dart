import 'package:nff_farmer_app/features/farms/domain/crop.dart';

/// How well a crop suits a kind of land.
enum CropFit { good, care, hard }

/// Stored by name: do not rename a value.
///
/// The matches are general guidance for the mockup. An agronomist must check
/// them before farmers rely on them.
enum LandKind {
  low('Low land that floods', 'Water stands here in the rains'),
  river('Riverside soil', 'Deep, dark and soft'),
  red('Red soil on high land', 'Water drains away quickly'),
  sandy('Sandy soil', 'Pale, loose, dries fast');

  const LandKind(this.label, this.description);

  final String label;
  final String description;

  String get picture => 'assets/pictures/land_$name.svg';

  List<Crop> crops(CropFit fit) => _matches[this]![fit]!;

  CropFit fitOf(Crop crop) => CropFit.values.firstWhere((CropFit f) => crops(f).contains(crop));

  /// Why the crop does or does not suit this land.
  String reasonFor(Crop crop) =>
      (crop == Crop.rice ? _riceReasons[this] : null) ?? _reasons[this]![fitOf(crop)]!;

  static const Map<LandKind, Map<CropFit, List<Crop>>> _matches =
      <LandKind, Map<CropFit, List<Crop>>>{
        LandKind.low: <CropFit, List<Crop>>{
          CropFit.good: <Crop>[Crop.rice],
          CropFit.care: <Crop>[Crop.vegetables, Crop.beans, Crop.corn],
          CropFit.hard: <Crop>[Crop.banana, Crop.cassava, Crop.mango, Crop.pepper, Crop.cashew],
        },
        LandKind.river: <CropFit, List<Crop>>{
          CropFit.good: <Crop>[Crop.banana, Crop.corn, Crop.vegetables, Crop.beans],
          CropFit.care: <Crop>[Crop.rice, Crop.mango, Crop.cassava],
          CropFit.hard: <Crop>[Crop.cashew, Crop.pepper],
        },
        LandKind.red: <CropFit, List<Crop>>{
          CropFit.good: <Crop>[
            Crop.corn,
            Crop.cassava,
            Crop.beans,
            Crop.pepper,
            Crop.cashew,
            Crop.mango,
          ],
          CropFit.care: <Crop>[Crop.banana, Crop.vegetables, Crop.rice],
          CropFit.hard: <Crop>[],
        },
        LandKind.sandy: <CropFit, List<Crop>>{
          CropFit.good: <Crop>[Crop.cassava, Crop.cashew],
          CropFit.care: <Crop>[Crop.mango, Crop.beans, Crop.corn, Crop.rice],
          CropFit.hard: <Crop>[Crop.banana, Crop.vegetables, Crop.pepper],
        },
      };

  static const Map<LandKind, String> _riceReasons = <LandKind, String>{
    LandKind.river: 'Needs banks around it to hold the water in.',
    LandKind.red: 'Only kinds that live on rain, not in standing water.',
  };

  static const Map<LandKind, Map<CropFit, String>> _reasons = <LandKind, Map<CropFit, String>>{
    LandKind.low: <CropFit, String>{
      CropFit.good: 'This land holds water well, and rice needs that.',
      CropFit.care: 'Only in the dry season, after the rice, on raised beds.',
      CropFit.hard: 'Standing water rots its roots.',
    },
    LandKind.river: <CropFit, String>{
      CropFit.good: 'Deep, rich soil that drains well. Watch the river in the flood months.',
      CropFit.care: 'Plant on the highest part, away from floods.',
      CropFit.hard: 'One flood can kill it, and it takes years to grow back.',
    },
    LandKind.red: <CropFit, String>{
      CropFit.good: 'Deep soil that drains well and lets roots grow down.',
      CropFit.care: 'Needs watering in the dry season.',
      CropFit.hard: '',
    },
    LandKind.sandy: <CropFit, String>{
      CropFit.good: 'Stands dry, sandy soil better than most crops.',
      CropFit.care: 'Needs compost and more water than on other land.',
      CropFit.hard: 'This soil dries out too fast for it.',
    },
  };
}
