import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';

/// Farms that stay on the phone, starting with the sample farms.
///
/// For the time in which the other pages still show sample data. With
/// `DataMode.local` the app uses [LocalFarmsRepository] alone.
class SavedSampleFarms implements FarmsRepository {
  SavedSampleFarms(this._farms, this._settings);

  static const String _done = 'farms.samplesAdded';

  final LocalFarmsRepository _farms;
  final SettingsDao _settings;

  Future<void> _addSamples() async {
    if ((await _settings.readAll())[_done] == 'true') {
      return;
    }
    for (final (int i, Farm farm) in sampleFarms().indexed) {
      await _farms.save(farm, addedAt: DateTime(2026, 1, 1 + i));
    }
    await _settings.writeAll(const <String, String>{_done: 'true'});
  }

  @override
  Stream<List<Farm>> watchAll() async* {
    await _addSamples();
    yield* _farms.watchAll();
  }

  @override
  Future<void> save(Farm farm) => _farms.save(farm);
}
