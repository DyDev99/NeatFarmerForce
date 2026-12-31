import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

/// Money in one month, in riel.
class MonthMoney extends Equatable {
  const MonthMoney({required this.month, required this.spent, required this.earned});

  /// 1 to 12.
  final int month;
  final int spent;
  final int earned;

  @override
  List<Object?> get props => <Object?>[month, spent, earned];
}

/// Money of one farm in one season.
class FarmMoney extends Equatable {
  const FarmMoney({
    required this.name,
    required this.crop,
    required this.hectares,
    required this.spent,
    required this.earned,
  });

  final String name;
  final String crop;
  final double hectares;
  final int spent;
  final int earned;

  int get kept => earned - spent;
  int get keptPerHectare => hectares == 0 ? 0 : (kept / hectares).round();

  @override
  List<Object?> get props => <Object?>[name, crop, hectares, spent, earned];
}

class SeasonReport extends Equatable {
  const SeasonReport({required this.months, required this.farms, required this.isFinished});

  /// Counts a season from the farm diary.
  factory SeasonReport.fromRecords(List<WorkRecord> records, List<Farm> farms) {
    final Map<(int, int), (int, int)> months = <(int, int), (int, int)>{};
    for (final WorkRecord r in records) {
      final (int, int) key = (r.at.year, r.at.month);
      final (int spent, int earned) = months[key] ?? (0, 0);
      months[key] = (spent + r.cost, earned + r.income);
    }
    final List<(int, int)> order = months.keys.toList()
      ..sort(((int, int) a, (int, int) b) => (a.$1 * 12 + a.$2).compareTo(b.$1 * 12 + b.$2));
    return SeasonReport(
      isFinished: false,
      months: <MonthMoney>[
        for (final (int, int) key in order)
          MonthMoney(month: key.$2, spent: months[key]!.$1, earned: months[key]!.$2),
      ],
      farms: <FarmMoney>[
        for (final Farm f in farms)
          FarmMoney(
            name: f.name,
            crop: f.crop.label,
            hectares: f.hectares,
            spent: _sum(records, f.id, (WorkRecord r) => r.cost),
            earned: _sum(records, f.id, (WorkRecord r) => r.income),
          ),
      ],
    );
  }

  static int _sum(List<WorkRecord> all, String farmId, int Function(WorkRecord r) pick) => all
      .where((WorkRecord r) => r.farmId == farmId)
      .fold<int>(0, (int sum, WorkRecord r) => sum + pick(r));

  final List<MonthMoney> months;
  final List<FarmMoney> farms;
  final bool isFinished;

  int get spent => months.fold<int>(0, (int sum, MonthMoney m) => sum + m.spent);
  int get earned => months.fold<int>(0, (int sum, MonthMoney m) => sum + m.earned);
  int get kept => earned - spent;

  @override
  List<Object?> get props => <Object?>[months, farms, isFinished];
}

/// Costs by group, biggest first. Groups without a cost are left out.
List<(CostGroup, int)> costsByGroup(Iterable<WorkRecord> records) {
  final Map<CostGroup, int> sums = <CostGroup, int>{};
  for (final WorkRecord r in records) {
    if (r.cost > 0) {
      sums[r.kind.costGroup] = (sums[r.kind.costGroup] ?? 0) + r.cost;
    }
  }
  return <(CostGroup, int)>[for (final MapEntry<CostGroup, int> e in sums.entries) (e.key, e.value)]
    ..sort(((CostGroup, int) a, (CostGroup, int) b) => b.$2.compareTo(a.$2));
}

/// Finished seasons. The running one is counted from the diary.
abstract interface class SeasonsRepository {
  Future<SeasonReport?> lastSeason();
}
