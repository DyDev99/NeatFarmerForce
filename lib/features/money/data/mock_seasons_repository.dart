import 'package:nff_farmer_app/features/money/domain/season_report.dart';

class MockSeasonsRepository implements SeasonsRepository {
  const MockSeasonsRepository();

  static const SeasonReport sample = SeasonReport(
    isFinished: true,
    months: <MonthMoney>[
      MonthMoney(month: 5, spent: 480000, earned: 0),
      MonthMoney(month: 6, spent: 390000, earned: 90000),
      MonthMoney(month: 7, spent: 260000, earned: 110000),
      MonthMoney(month: 8, spent: 210000, earned: 130000),
      MonthMoney(month: 9, spent: 180000, earned: 120000),
      MonthMoney(month: 10, spent: 120000, earned: 2460000),
    ],
    farms: <FarmMoney>[
      FarmMoney(name: 'Canal field', crop: 'Rice', hectares: .8, spent: 780000, earned: 1400000),
      FarmMoney(name: 'Road field', crop: 'Corn', hectares: .5, spent: 620000, earned: 790000),
      FarmMoney(
        name: 'Banana garden',
        crop: 'Bananas',
        hectares: .3,
        spent: 240000,
        earned: 720000,
      ),
    ],
  );

  @override
  Future<SeasonReport?> lastSeason() async => sample;
}

/// A new phone has no finished season yet.
class EmptySeasonsRepository implements SeasonsRepository {
  const EmptySeasonsRepository();

  @override
  Future<SeasonReport?> lastSeason() async => null;
}
