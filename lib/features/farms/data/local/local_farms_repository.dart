import 'package:drift/drift.dart' show Value;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/data/local/farms_dao.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';

class LocalFarmsRepository implements FarmsRepository {
  const LocalFarmsRepository(this._dao);

  final FarmsDao _dao;

  @override
  Stream<List<Farm>> watchAll() => _dao.watchAll().map(
    (List<(FarmRow, List<BorderPointRow>)> rows) => <Farm>[
      for (final (FarmRow r, List<BorderPointRow> points) in rows)
        Farm(
          id: r.id,
          name: r.name,
          crop: r.crop,
          land: r.land,
          hectares: r.hectares,
          plantedOn: r.plantedOn,
          plants: r.plants,
          plantsWithFruit: r.plantsWithFruit,
          status: r.status,
          border: <MapPoint>[for (final BorderPointRow p in points) MapPoint(p.y, p.x)],
          position: switch ((r.latitude, r.longitude)) {
            (final double latitude, final double longitude) => MapPoint(latitude, longitude),
            _ => null,
          },
        ),
    ],
  );

  @override
  Future<void> save(Farm f, {DateTime? addedAt}) => _dao.save(
    FarmRowsCompanion.insert(
      id: f.id,
      name: f.name,
      crop: f.crop,
      land: f.land,
      hectares: f.hectares,
      plantedOn: Value<DateTime?>(f.plantedOn),
      plants: Value<int?>(f.plants),
      plantsWithFruit: Value<int?>(f.plantsWithFruit),
      status: f.status,
      // The real time, also while the sample clock stands still.
      addedAt: addedAt ?? DateTime.now(),
      latitude: Value<double?>(f.position?.latitude),
      longitude: Value<double?>(f.position?.longitude),
    ),
    <BorderPointRowsCompanion>[
      for (final (int i, MapPoint p) in f.border.indexed)
        BorderPointRowsCompanion.insert(farmId: f.id, position: i, x: p.longitude, y: p.latitude),
    ],
  );

  @override
  Future<void> remove(String id) => _dao.remove(id);
}
