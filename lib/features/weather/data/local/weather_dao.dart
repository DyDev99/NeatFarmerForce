import 'package:drift/drift.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/weather/data/local/weather_table.dart';

part 'weather_dao.g.dart';

@DriftAccessor(tables: <Type>[WeatherRows])
class WeatherDao extends DatabaseAccessor<AppDatabase> with _$WeatherDaoMixin {
  WeatherDao(super.db);

  Future<WeatherRow?> find(String place) => (select(
    weatherRows,
  )..where(($WeatherRowsTable t) => t.place.equals(place))).getSingleOrNull();

  /// Keeps the saved outlook when there is no new one.
  Future<void> keep(String place, String answer, DateTime at, {String? outlook}) =>
      transaction(() async {
        await into(weatherRows).insertOnConflictUpdate(
          WeatherRowsCompanion.insert(
            place: place,
            answer: answer,
            loadedAt: at,
            outlook: outlook == null ? const Value<String?>.absent() : Value<String?>(outlook),
            outlookAt: outlook == null ? const Value<DateTime?>.absent() : Value<DateTime?>(at),
          ),
        );
        // A forecast reaches 16 days. Older ones say nothing.
        await (delete(weatherRows)..where(
              ($WeatherRowsTable t) =>
                  t.loadedAt.isSmallerThanValue(at.subtract(const Duration(days: 16))),
            ))
            .go();
      });
}
