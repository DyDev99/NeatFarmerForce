import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';

/// Every field has a color of its own, to tell neighbours apart. Strong on the
/// green and brown of the land, and never white: that is for official lines.
abstract final class FieldColors {
  static const List<Color> _all = <Color>[
    Color(0xFFFFD84D),
    Color(0xFF6FE3FF),
    Color(0xFFFF9F43),
    Color(0xFFFFA6CF),
    Color(0xFFC6F76B),
  ];

  /// The color of [farm], the same on every map.
  static Color of(Farm farm, List<Farm> farms) {
    final int i = farms.indexWhere((Farm f) => f.id == farm.id);
    return _all[i < 0 ? 0 : i % _all.length];
  }
}
