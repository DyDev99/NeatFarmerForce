import 'package:nff_farmer_app/features/records/domain/work_record.dart';

/// The season of the design. Money, analysis and the farm diaries are all
/// counted from these lines: 895,000 riel spent and 480,000 riel earned.
List<WorkRecord> sampleRecords() {
  int number = 0;
  WorkRecord line(
    String farm,
    WorkKind kind,
    int amount,
    DateTime at, {
    int cost = 0,
    int income = 0,
    String? title,
  }) => WorkRecord(
    id: 'sample-${number++}',
    farmId: farm,
    kind: kind,
    amount: amount,
    at: at,
    cost: cost,
    income: income,
    title: title,
  );

  final List<WorkRecord> all = <WorkRecord>[
    // Canal field, rice: 410,000 spent
    line('canal', WorkKind.water, 5, DateTime(2026, 12, 31), cost: 25000, title: 'Let water in'),
    line('canal', WorkKind.weed, 3, DateTime(2026, 12, 27), cost: 90000),
    line('canal', WorkKind.feed, 1, DateTime(2026, 12, 20), cost: 120000),
    line('canal', WorkKind.plant, 40, DateTime(2026, 12), cost: 60000),
    line('canal', WorkKind.water, 10, DateTime(2026, 11, 29), cost: 35000, title: 'Let water in'),
    line(
      'canal',
      WorkKind.other,
      6,
      DateTime(2026, 11, 26),
      cost: 30000,
      title: 'Plowed the field',
    ),
    line(
      'canal',
      WorkKind.feed,
      1,
      DateTime(2026, 11, 25),
      cost: 30000,
      title: 'Compost, 6 baskets',
    ),
    line('canal', WorkKind.spray, 1, DateTime(2026, 11, 20), cost: 20000),
    // Road field, corn: 365,000 spent
    line('road', WorkKind.weed, 3, DateTime(2027, 1, 2), cost: 90000, title: 'Hoed the rows'),
    line('road', WorkKind.feed, 1, DateTime(2026, 12, 18), cost: 120000),
    line('road', WorkKind.plant, 10, DateTime(2026, 11, 9), cost: 60000),
    line(
      'road',
      WorkKind.feed,
      1,
      DateTime(2026, 11, 8),
      cost: 50000,
      title: 'Compost, 10 baskets',
    ),
    line('road', WorkKind.water, 3, DateTime(2026, 11, 7), cost: 15000),
    line('road', WorkKind.spray, 2, DateTime(2026, 11, 3), cost: 30000),
    // Banana garden: 120,000 spent, 480,000 earned
    line(
      'banana',
      WorkKind.harvest,
      6,
      DateTime(2027, 1, 4),
      cost: 30000,
      income: 150000,
      title: 'Sold 6 bunches',
    ),
    line('banana', WorkKind.other, 2, DateTime(2026, 12, 30), title: 'Tied up 5 plants'),
    line(
      'banana',
      WorkKind.feed,
      8,
      DateTime(2026, 12, 22),
      cost: 40000,
      title: 'Compost, 8 baskets',
    ),
    line(
      'banana',
      WorkKind.harvest,
      4,
      DateTime(2026, 12, 19),
      income: 110000,
      title: 'Sold 4 bunches',
    ),
    line(
      'banana',
      WorkKind.harvest,
      4,
      DateTime(2026, 12, 12),
      income: 110000,
      title: 'Sold 4 bunches',
    ),
    line('banana', WorkKind.water, 3, DateTime(2026, 11, 28), cost: 25000),
    line(
      'banana',
      WorkKind.harvest,
      4,
      DateTime(2026, 11, 21),
      income: 110000,
      title: 'Sold 4 bunches',
    ),
    line('banana', WorkKind.spray, 1, DateTime(2026, 11, 14), cost: 10000),
    line(
      'banana',
      WorkKind.plant,
      5,
      DateTime(2026, 11, 5),
      cost: 15000,
      title: 'Planted 5 new shoots',
    ),
  ];
  return all..sort((WorkRecord a, WorkRecord b) => b.at.compareTo(a.at));
}
