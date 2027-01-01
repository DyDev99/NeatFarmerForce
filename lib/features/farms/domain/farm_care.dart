import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/extensions/date_extensions.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';

/// What a farm can ask for. The first one is the most urgent.
enum FarmNeed {
  harvest('Ready to harvest', 'Time to harvest', WorkKind.harvest),
  water('Needs water', 'Water the plants today', WorkKind.water),
  feed('Needs fertilizer', 'Give fertilizer', WorkKind.feed),
  look('Needs a look', 'Walk through this farm', WorkKind.other);

  const FarmNeed(this.status, this.job, this.work);

  /// How the farm is, in two or three words.
  final String status;

  /// What the farmer should do.
  final String job;

  /// What the farmer writes in the diary when it is done.
  final WorkKind work;
}

/// One thing to do on one farm, and why.
class FarmTask extends Equatable {
  const FarmTask({
    required this.farm,
    required this.need,
    required this.reason,
    required this.daysLate,
    this.values = const <String, Object>{},
  });

  final Farm farm;
  final FarmNeed need;

  /// English text with places for [values].
  final String reason;
  final Map<String, Object> values;
  final int daysLate;

  String get job =>
      need == FarmNeed.water && farm.crop == Crop.rice ? 'Let water in today' : need.job;

  /// The most urgent first.
  static int byUrgency(FarmTask a, FarmTask b) {
    final int byNeed = a.need.index.compareTo(b.need.index);
    return byNeed != 0 ? byNeed : b.daysLate.compareTo(a.daysLate);
  }

  @override
  List<Object?> get props => <Object?>[farm, need, reason, values, daysLate];
}

/// A day of a farm that the calendar shows.
enum FarmEventKind {
  planting('Planting', WorkKind.plant),
  feed('Fertilizer is due', WorkKind.feed),
  harvest('Harvest expected', WorkKind.harvest);

  const FarmEventKind(this.label, this.work);

  final String label;
  final WorkKind work;
}

class FarmEvent extends Equatable {
  const FarmEvent(this.kind, this.day);

  final FarmEventKind kind;
  final DateTime day;

  @override
  List<Object?> get props => <Object?>[kind, day];
}

/// Works out what a farm needs from its crop, its planting day and its diary.
///
/// The numbers of days are general guidance. An agronomist must check them
/// before farmers rely on them.
class FarmCare {
  const FarmCare._({
    required this.farm,
    required this.tasks,
    required this.status,
    this.events = const <FarmEvent>[],
  });

  /// [rainMm] is the rain that is likely in the next 24 hours. A ticked job
  /// counts like a record of the same work.
  factory FarmCare.of(
    Farm saved,
    List<WorkRecord> allRecords,
    DateTime now, {
    double rainMm = 0,
    List<JobTick> ticks = const <JobTick>[],
  }) {
    final List<(WorkKind, DateTime)> diary = <(WorkKind, DateTime)>[
      for (final WorkRecord r in allRecords)
        if (r.farmId == saved.id) (r.kind, r.at),
      for (final JobTick t in ticks)
        if (t.farmId == saved.id) (t.need.work, t.day),
    ];
    DateTime? last([WorkKind? kind]) => diary
        .where(((WorkKind, DateTime) d) => kind == null || d.$1 == kind)
        .map(((WorkKind, DateTime) d) => d.$2)
        .fold<DateTime?>(null, _later);

    final int? season = saved.crop.daysToHarvest;
    final DateTime? harvested = season == null ? null : last(WorkKind.harvest);
    final DateTime? sown = last(WorkKind.plant);
    DateTime? planted = saved.plantedOn;
    final bool isNewSeason =
        planted != null &&
        sown != null &&
        harvested != null &&
        !harvested.isBefore(planted) &&
        sown.isAfter(harvested);
    if (planted == null || isNewSeason) {
      planted = sown;
    }
    final Farm farm = planted == saved.plantedOn || planted == null
        ? saved
        : saved.withPlantedOn(planted);

    final List<FarmEvent> events = <FarmEvent>[
      if (planted != null) FarmEvent(FarmEventKind.planting, planted.dayOnly),
    ];
    FarmCare result(String status, [List<FarmTask> tasks = const <FarmTask>[]]) =>
        FarmCare._(farm: farm, tasks: tasks, status: status, events: events);

    if (planted == null && farm.plants == null) {
      return result(notPlanted);
    }
    if (planted != null && harvested != null && !harvested.isBefore(planted)) {
      return result(harvestedStatus);
    }

    final int day = farm.dayOf(now) ?? 0;
    final DateTime today = now.dayOnly;
    DateTime notPast(DateTime d) => d.isBefore(today) ? today : d;
    if (planted != null && season != null) {
      events.add(FarmEvent(FarmEventKind.harvest, notPast(_after(planted, season))));
    }
    final int? feedEvery = _feedEvery[farm.crop];
    final DateTime? fed = _later(last(WorkKind.feed), planted);
    if (feedEvery != null && fed != null) {
      final DateTime next = notPast(_after(fed, feedEvery));
      if (season == null || _daysBetween(planted!, next) <= season * _feedUntil) {
        events.add(FarmEvent(FarmEventKind.feed, next));
      }
    }
    if (season != null && day >= season) {
      return result(FarmNeed.harvest.status, <FarmTask>[
        FarmTask(
          farm: farm,
          need: FarmNeed.harvest,
          reason: 'Day {n} of about {all}',
          values: <String, Object>{'n': day, 'all': season},
          daysLate: day - season,
        ),
      ]);
    }

    /// Asks for [need] when its last time, or planting, is [every] days ago.
    FarmTask? due(FarmNeed need, int? every, DateTime? done, String ago, String never) {
      final DateTime? from = _later(done, planted);
      if (every == null || from == null) {
        return null;
      }
      final int days = _daysBetween(from, now);
      if (days < every) {
        return null;
      }
      final bool written =
          done != null && (planted == null || !done.dayOnly.isBefore(planted.dayOnly));
      return FarmTask(
        farm: farm,
        need: need,
        reason: written ? ago : never,
        values: written ? <String, Object>{'n': days} : const <String, Object>{},
        daysLate: days - every,
      );
    }

    final List<FarmTask> tasks = <FarmTask>[
      ?due(
        FarmNeed.water,
        _waterEvery(farm.crop, day, now),
        last(WorkKind.water),
        'Last watered {n} days ago',
        'No watering written down yet',
      ),
      ?due(
        FarmNeed.feed,
        season != null && day > season * _feedUntil ? null : feedEvery,
        last(WorkKind.feed),
        'Last fertilizer {n} days ago',
        'No fertilizer written down yet',
      ),
    ];
    if (tasks.isNotEmpty && rainMm >= WeatherAdvice.washAwayMm) {
      // Rain waters the plants, and washes fertilizer away.
      return result(rainComing);
    }
    if (tasks.isEmpty) {
      final FarmTask? look = due(
        FarmNeed.look,
        _lookEvery,
        last(),
        'Nothing written for {n} days',
        'Nothing written down yet',
      );
      if (look != null) {
        tasks.add(look);
      }
    }
    return result(tasks.isEmpty ? growingWell : tasks.first.need.status, tasks);
  }

  static const String notPlanted = 'Not planted yet';
  static const String harvestedStatus = 'Harvested';
  static const String growingWell = 'Growing well';

  /// Water or fertilizer is due, but rain will fall first.
  static const String rainComing = 'Rain is coming';

  /// The farm, with its planting day corrected by the diary.
  final Farm farm;

  /// The most urgent first. Empty when the farm is fine.
  final List<FarmTask> tasks;

  /// English. Translate it with `context.tr`.
  final String status;

  /// Planting, the next fertilizer and the expected harvest. What is late
  /// stands on today.
  final List<FarmEvent> events;

  bool get isGood => tasks.isEmpty;

  /// The land is empty: before planting, or after the harvest.
  bool get waitsForPlanting => status == notPlanted || status == harvestedStatus;

  /// Everything to do on all farms, the most urgent first.
  static List<FarmTask> tasksOf(Iterable<FarmCare> farms) =>
      <FarmTask>[for (final FarmCare f in farms) ...f.tasks]..sort(FarmTask.byUrgency);

  static const int _lookEvery = 7;

  /// The last part of a season needs no fertilizer.
  static const double _feedUntil = .7;

  static const Map<Crop, int> _feedEvery = <Crop, int>{
    Crop.rice: 30,
    Crop.corn: 30,
    Crop.vegetables: 20,
    Crop.banana: 60,
    Crop.cassava: 60,
  };

  static const Map<Crop, int> _waterDays = <Crop, int>{
    Crop.rice: 6,
    Crop.corn: 7,
    Crop.vegetables: 2,
    Crop.beans: 7,
    Crop.banana: 5,
    Crop.pepper: 4,
    Crop.mango: 14,
  };

  /// Rice wants standing water all year, but a dry field before the harvest.
  /// Other crops live on the rain from May to October.
  static int? _waterEvery(Crop crop, int day, DateTime now) {
    final bool needsIt = crop == Crop.rice
        ? day < crop.daysToHarvest! - 14
        : now.month >= DateTime.november || now.month <= DateTime.april;
    return needsIt ? _waterDays[crop] : null;
  }

  static DateTime _after(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

  static DateTime? _later(DateTime? a, DateTime? b) =>
      a == null ? b : (b == null || a.isAfter(b) ? a : b);

  static int _daysBetween(DateTime from, DateTime to) =>
      (to.dayOnly.difference(from.dayOnly).inHours / 24).round();
}
