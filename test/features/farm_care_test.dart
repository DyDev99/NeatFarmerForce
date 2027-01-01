import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

void main() {
  final DateTime now = DateTime(2027, 1, 20, 7);
  DateTime ago(int days) => DateTime(2027, 1, 20 - days, 16);

  Farm farm(Crop crop, {int? planted, String id = 'a'}) => Farm(
    id: id,
    name: id,
    crop: crop,
    land: LandKind.low,
    hectares: 1,
    plantedOn: planted == null ? null : ago(planted),
  );
  WorkRecord did(WorkKind kind, int days, {String farm = 'a'}) => WorkRecord(
    id: '$farm-${kind.name}-$days',
    farmId: farm,
    kind: kind,
    amount: 1,
    at: ago(days),
  );
  List<FarmNeed> needs(FarmCare care) => care.tasks.map((FarmTask t) => t.need).toList();

  test('rice asks for water after 6 days, not after 5', () {
    final Farm rice = farm(Crop.rice, planted: 20);
    expect(FarmCare.of(rice, <WorkRecord>[did(WorkKind.water, 5)], now).isGood, isTrue);
    final FarmCare late = FarmCare.of(rice, <WorkRecord>[did(WorkKind.water, 6)], now);
    expect(late.status, 'Needs water');
    expect(late.tasks.single.reason, 'Last watered {n} days ago');
    expect(late.tasks.single.values, <String, Object>{'n': 6});
  });

  test('a new farm without a diary does not invent a last day', () {
    final FarmCare care = FarmCare.of(farm(Crop.rice, planted: 15), const <WorkRecord>[], now);
    expect(care.tasks.single.reason, 'No watering written down yet');
    expect(FarmCare.of(farm(Crop.rice, planted: 3), const <WorkRecord>[], now).isGood, isTrue);
  });

  test('heavy rain waters the rice, light rain does not', () {
    final Farm rice = farm(Crop.rice, planted: 15);
    FarmCare after(double mm) => FarmCare.of(rice, const <WorkRecord>[], now, rainMm: mm);
    expect(after(20).status, FarmCare.rainComing);
    expect(after(20).isGood, isTrue);
    expect(needs(after(2)), <FarmNeed>[FarmNeed.water]);
  });

  test('the diary of another farm does not count', () {
    final FarmCare care = FarmCare.of(farm(Crop.rice, planted: 15), <WorkRecord>[
      did(WorkKind.water, 0, farm: 'b'),
    ], now);
    expect(needs(care), <FarmNeed>[FarmNeed.water]);
  });

  test('rice dries before the harvest, then asks for it, until it is in', () {
    final List<WorkRecord> fed = <WorkRecord>[did(WorkKind.weed, 2)];
    expect(FarmCare.of(farm(Crop.rice, planted: 100), fed, now).isGood, isTrue);
    final Farm ripe = farm(Crop.rice, planted: 112);
    expect(needs(FarmCare.of(ripe, fed, now)), <FarmNeed>[FarmNeed.harvest]);

    final FarmCare done = FarmCare.of(ripe, <WorkRecord>[did(WorkKind.harvest, 0)], now);
    expect(done.isGood, isTrue);
    expect(done.waitsForPlanting, isTrue);
  });

  test('planting after the harvest starts a new season', () {
    final FarmCare care = FarmCare.of(farm(Crop.rice, planted: 130), <WorkRecord>[
      did(WorkKind.plant, 4),
      did(WorkKind.harvest, 15),
    ], now);
    expect(care.status, 'Growing well');
    expect(care.farm.dayOf(now), 4);
  });

  test('land without plants waits, until planting is written down', () {
    final Farm empty = farm(Crop.corn);
    expect(FarmCare.of(empty, const <WorkRecord>[], now).status, 'Not planted yet');
    final FarmCare sown = FarmCare.of(empty, <WorkRecord>[did(WorkKind.plant, 1)], now);
    expect(sown.status, 'Growing well');
    expect(sown.farm.dayOf(now), 1);
  });

  test('corn lives on the rain in July, but somebody should look', () {
    final Farm corn = Farm(
      id: 'a',
      name: 'a',
      crop: Crop.corn,
      land: LandKind.red,
      hectares: 1,
      plantedOn: DateTime(2027, 7, 1),
    );
    final FarmCare care = FarmCare.of(corn, const <WorkRecord>[], DateTime(2027, 7, 15));
    expect(needs(care), <FarmNeed>[FarmNeed.look]);
  });

  test('all farms together: harvest first, then the longest wait for water', () {
    final List<FarmTask> tasks = FarmCare.tasksOf(
      <Farm>[
        farm(Crop.rice, planted: 12, id: 'rice'),
        farm(Crop.corn, planted: 20, id: 'corn'),
        farm(Crop.cassava, planted: 5, id: 'fine'),
        farm(Crop.beans, planted: 80, id: 'beans'),
      ].map((Farm f) => FarmCare.of(f, const <WorkRecord>[], now)),
    );
    expect(tasks.map((FarmTask t) => t.farm.id), <String>['beans', 'corn', 'rice']);
  });
}
