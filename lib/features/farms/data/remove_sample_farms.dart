import 'package:nff_farmer_app/features/farms/data/local/farms_dao.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';

/// The farms of the farmer, without the samples that older versions added.
///
/// A sample farm that the farmer changed, such as with an own border, stays.
class FarmsWithoutSamples implements FarmsRepository {
  FarmsWithoutSamples(this._dao, this._settings) : _farms = LocalFarmsRepository(_dao);

  static const String _added = 'farms.samplesAdded';

  final FarmsDao _dao;
  final SettingsDao _settings;
  final LocalFarmsRepository _farms;

  Future<void> _removeSamples() async {
    if ((await _settings.readAll())[_added] != 'true') {
      return;
    }
    final List<Farm> samples = sampleFarms();
    for (final Farm farm in await _farms.watchAll().first) {
      if (samples.contains(farm)) {
        await _dao.erase(farm.id);
      }
    }
    await _settings.writeAll(const <String, String>{_added: 'removed'});
  }

  @override
  Stream<List<Farm>> watchAll() async* {
    await _removeSamples();
    yield* _farms.watchAll();
  }

  @override
  Future<void> save(Farm farm) => _farms.save(farm);

  @override
  Future<void> remove(String id) => _farms.remove(id);
}
