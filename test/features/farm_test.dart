import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';

import '../support/ground.dart';

void main() {
  final Farm rice = Farm(
    id: 'a',
    name: 'Canal field',
    crop: Crop.rice,
    land: LandKind.low,
    hectares: .5,
    plantedOn: DateTime(2026, 12, 1, 23),
  );

  test('days count by date, not by hour', () {
    expect(rice.dayOf(DateTime(2027, 1, 6, 6)), 36);
  });

  test('the growth picture follows the days', () {
    expect(rice.stageOn(DateTime(2026, 12, 5)), 0);
    expect(rice.stageOn(DateTime(2027, 1, 6)), 1);
    expect(rice.stageOn(DateTime(2027, 2, 10)), 2);
    expect(rice.stageOn(DateTime(2027, 3, 20)), 3);
  });

  test('a new border sets the size too', () {
    final Farm measured = rice.withBorder(<MapPoint>[at(0, 0), at(100, 0), at(100, 84), at(0, 84)]);
    expect(measured.hectares, .84);
    expect(measured.hasBorder, isTrue);
    expect(measured.name, rice.name);
  });
}
