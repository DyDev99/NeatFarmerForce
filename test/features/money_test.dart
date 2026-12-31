import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/records/data/sample_records.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

void main() {
  test('totals by month, by farm and by group agree', () {
    final List<WorkRecord> records = sampleRecords();
    final SeasonReport report = SeasonReport.fromRecords(records, sampleFarms());

    expect(report.spent, 895000);
    expect(report.earned, 480000);
    expect(report.kept, -415000);
    expect(report.months.map((MonthMoney m) => m.month), <int>[11, 12, 1]);
    expect(report.farms.fold<int>(0, (int s, FarmMoney f) => s + f.spent), report.spent);
    expect(
      costsByGroup(records).fold<int>(0, (int s, (CostGroup, int) c) => s + c.$2),
      report.spent,
    );
    expect(costsByGroup(records).first, (CostGroup.fertilizer, 360000));
  });

  test('a farm without a size does not divide by zero', () {
    const FarmMoney farm = FarmMoney(name: 'New', crop: 'Rice', hectares: 0, spent: 10, earned: 20);
    expect(farm.keptPerHectare, 0);
  });

  test('an empty diary gives an empty report', () {
    final SeasonReport report = SeasonReport.fromRecords(const <WorkRecord>[], sampleFarms());
    expect(report.months, isEmpty);
    expect(report.kept, 0);
  });
}
