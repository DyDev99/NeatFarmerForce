import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';

/// How a record reads: `Fertilizer, 1 bag`, `Weeded, 3 people`.
extension RecordWords on WorkRecord {
  String words(BuildContext context) => title != null
      ? context.tr(title!)
      : context.tr('{work}, {n} {unit}', <String, Object>{
          'work': context.tr(_done(kind)),
          'n': amount,
          'unit': context.tr(_unit),
        });

  String get _unit => kind == WorkKind.plant ? 'kg seed' : kind.unitFor(amount);

  static String _done(WorkKind kind) => switch (kind) {
    WorkKind.water => 'Let water in',
    WorkKind.plant => 'Planted',
    WorkKind.weed => 'Weeded',
    WorkKind.feed => 'Fertilizer',
    WorkKind.spray => 'Sprayed',
    WorkKind.harvest => 'Harvested',
    WorkKind.buy => 'Bought',
    WorkKind.other => 'Other work',
  };
}
