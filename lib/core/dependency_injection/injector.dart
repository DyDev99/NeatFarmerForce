import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/account/account_module.dart';
import 'package:nff_farmer_app/features/account/data/mock_google_accounts.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';
import 'package:nff_farmer_app/features/farms/data/sample_location.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/features/farms/farms_module.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/home/home_module.dart';
import 'package:nff_farmer_app/features/money/money_module.dart';
import 'package:nff_farmer_app/features/photos/photos_module.dart';
import 'package:nff_farmer_app/features/places/data/asset_places_repository.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/places_module.dart';
import 'package:nff_farmer_app/features/records/records_module.dart';
import 'package:nff_farmer_app/features/settings/settings_module.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/sync_module.dart';
import 'package:nff_farmer_app/features/weather/weather_module.dart';

final GetIt locator = GetIt.instance;

const List<FeatureModule> _modules = <FeatureModule>[
  SettingsModule(),
  AccountModule(),
  PlacesModule(),
  FarmsModule(),
  RecordsModule(),
  HomeModule(),
  PhotosModule(),
  SyncModule(),
  WeatherModule(),
  MoneyModule(),
];

/// Registers every module. Call it once, before `runApp`.
///
/// Nothing opens the database until a repository asks for it, so
/// [DataMode.mock] never touches SQLite.
///
/// Without [google] a sample person signs in. Without [map] and [location] the
/// maps show a sample picture. Tests give their own [sync].
void configureDependencies({
  DataMode mode = DataMode.mock,
  AppDatabase? database,
  GoogleAccounts google = const MockGoogleAccounts(),
  PlacesRepository places = const AssetPlacesRepository(),
  MapSource map = MapSource.picture,
  PhoneLocation location = const SampleLocation(),
  SyncService? sync,
}) {
  AppClock.stopAt(mode == DataMode.mock ? AppClock.sampleNow : null);
  locator.registerLazySingleton<AppDatabase>(
    () => database ?? AppDatabase(),
    dispose: (AppDatabase db) => db.close(),
  );
  locator.registerSingleton<DataMode>(mode);
  locator.registerSingleton<GoogleAccounts>(google);
  locator.registerSingleton<PlacesRepository>(places);
  locator.registerSingleton<MapSource>(map);
  locator.registerSingleton<PhoneLocation>(location);
  for (final FeatureModule module in _modules) {
    module.register(locator, mode);
  }
  if (sync != null) {
    locator
      ..unregister<SyncService>()
      ..registerSingleton<SyncService>(sync, dispose: (SyncService s) => s.close());
  }
}
