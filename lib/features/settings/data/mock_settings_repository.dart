import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/domain/settings_repository.dart';

/// Keeps settings until the app closes.
class MockSettingsRepository implements SettingsRepository {
  MockSettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;
}
