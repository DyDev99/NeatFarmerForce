import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/core/utilities/mock_store.dart';
import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';

class MockFarmsRepository implements FarmsRepository {
  MockFarmsRepository({List<Farm>? seed, Duration latency = AppConstants.mockLatency})
    : _store = MockStore<Farm>(seed ?? sampleFarms(), latency: latency);

  final MockStore<Farm> _store;

  @override
  Stream<List<Farm>> watchAll() => _store.watch();

  @override
  Future<void> save(Farm farm) async => _store.update((List<Farm> all) {
    final int i = all.indexWhere((Farm f) => f.id == farm.id);
    return i < 0 ? (all..add(farm)) : (all..[i] = farm);
  });

  @override
  Future<void> remove(String id) async =>
      _store.update((List<Farm> all) => all..removeWhere((Farm f) => f.id == id));
}
