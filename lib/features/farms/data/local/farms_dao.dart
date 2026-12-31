import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_tables.dart';

part 'farms_dao.g.dart';

@DriftAccessor(tables: <Type>[FarmRows, BorderPointRows])
class FarmsDao extends DatabaseAccessor<AppDatabase> with _$FarmsDaoMixin {
  FarmsDao(super.db);

  /// Each farm with its corners in order.
  Stream<List<(FarmRow, List<BorderPointRow>)>> watchAll() {
    final JoinedSelectStatement<HasResultSet, Object?> query =
        select(farmRows).join(<Join<HasResultSet, Object?>>[
          leftOuterJoin(borderPointRows, borderPointRows.farmId.equalsExp(farmRows.id)),
        ])..orderBy(<OrderingTerm>[
          OrderingTerm.asc(farmRows.addedAt),
          OrderingTerm.asc(farmRows.id),
          OrderingTerm.asc(borderPointRows.position),
        ]);
    return query.watch().map((List<TypedResult> rows) {
      final Map<String, (FarmRow, List<BorderPointRow>)> farms =
          <String, (FarmRow, List<BorderPointRow>)>{};
      for (final TypedResult row in rows) {
        final FarmRow farm = row.readTable(farmRows);
        final BorderPointRow? point = row.readTableOrNull(borderPointRows);
        final (FarmRow, List<BorderPointRow>) entry = farms.putIfAbsent(
          farm.id,
          () => (farm, <BorderPointRow>[]),
        );
        if (point != null) {
          entry.$2.add(point);
        }
      }
      return farms.values.toList();
    });
  }

  /// Writes a farm and its border together, or not at all.
  Future<void> save(FarmRowsCompanion farm, List<BorderPointRowsCompanion> border) =>
      transaction(() async {
        await into(farmRows).insert(
          farm,
          onConflict: DoUpdate<$FarmRowsTable, FarmRow>(
            // The day a farm was added never changes.
            (_) => farm.copyWith(addedAt: const Value<DateTime>.absent()),
          ),
        );
        await (delete(
          borderPointRows,
        )..where(($BorderPointRowsTable t) => t.farmId.equals(farm.id.value))).go();
        await batch((Batch b) => b.insertAll(borderPointRows, border));
      });
}
