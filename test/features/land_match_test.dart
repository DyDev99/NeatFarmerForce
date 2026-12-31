import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

void main() {
  test('every land lists every crop exactly once', () {
    for (final LandKind land in LandKind.values) {
      final List<Crop> all = <Crop>[for (final CropFit f in CropFit.values) ...land.crops(f)];
      expect(all.length, Crop.values.length, reason: land.name);
      expect(all.toSet(), Crop.values.toSet(), reason: land.name);
    }
  });
}
