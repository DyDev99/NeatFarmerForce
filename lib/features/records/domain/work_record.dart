import 'package:equatable/equatable.dart';

/// Where a cost is counted. Null means it is not a farm cost.
enum CostGroup {
  fertilizer('Fertilizer'),
  workers('Workers'),
  seed('Seed'),
  pump('Water pump'),
  spraying('Spraying'),
  other('Other things');

  const CostGroup(this.label);

  final String label;
}

/// What a farmer did. Stored by name: do not rename a value.
enum WorkKind {
  water('Water', 'How deep is it now?', 'cm', 'cm', 5, 0, CostGroup.pump),
  plant('Planting', 'How much seed?', 'kg', 'kg', 20, 60000, CostGroup.seed),
  weed('Weeding', 'How many people?', 'person', 'people', 2, 0, CostGroup.workers),
  feed('Fertilizer', 'How much?', 'bag', 'bags', 1, 120000, CostGroup.fertilizer),
  spray('Spraying', 'How much?', 'tank', 'tanks', 2, 30000, CostGroup.spraying),
  harvest('Harvest', 'How much?', 'sack', 'sacks', 12, 0, CostGroup.workers),
  buy('I bought', 'How many?', 'item', 'items', 1, 40000, CostGroup.other),
  other('Other work', 'How many hours?', 'hour', 'hours', 2, 0, CostGroup.workers);

  const WorkKind(
    this.label,
    this.question,
    this.unitOne,
    this.unitMany,
    this.usualAmount,
    this.usualCost,
    this.costGroup,
  );

  final String label;
  final String question;
  final String unitOne;
  final String unitMany;

  /// Starting values of the form, so that most records need no typing.
  final int usualAmount;
  final int usualCost;
  final CostGroup costGroup;

  /// A harvest brings money in. Everything else costs money.
  bool get earns => this == harvest;

  String get picture => 'assets/pictures/work_$name.svg';

  String unitFor(int amount) => amount == 1 ? unitOne : unitMany;
}

/// One line in the farm diary.
class WorkRecord extends Equatable {
  const WorkRecord({
    required this.id,
    required this.farmId,
    required this.kind,
    required this.amount,
    required this.at,
    this.cost = 0,
    this.income = 0,
    this.title,
  });

  final String id;
  final String farmId;
  final WorkKind kind;
  final int amount;
  final DateTime at;

  /// In riel.
  final int cost;
  final int income;

  /// Own words. Null shows the kind and the amount.
  final String? title;

  @override
  List<Object?> get props => <Object?>[id, farmId, kind, amount, at, cost, income, title];
}
