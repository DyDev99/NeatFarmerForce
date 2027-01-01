import 'package:flutter/foundation.dart';
import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/features/farms/data/local/local_farms_repository.dart';
import 'package:nff_farmer_app/features/farms/data/remove_sample_farms.dart';
import 'package:nff_farmer_app/features/photos/data/photo_files.dart';
import 'package:nff_farmer_app/features/settings/data/local/local_settings_repository.dart';
import 'package:nff_farmer_app/features/sync/data/outbox_sync_service.dart';
import 'package:nff_farmer_app/features/sync/data/phone_network.dart';
import 'package:nff_farmer_app/features/sync/data/server_address.dart';
import 'package:nff_farmer_app/features/sync/data/session_store.dart';
import 'package:nff_farmer_app/features/sync/data/supabase_server.dart';
import 'package:nff_farmer_app/features/weather/data/open_meteo_weather_repository.dart';
import 'package:nff_farmer_app/features/weather/data/phone_notices.dart';
import 'package:nff_farmer_app/features/weather/data/weather_notices.dart';
import 'package:workmanager/workmanager.dart';

/// Also in `Info.plist` and `AppDelegate.swift`.
const String _task = 'com.neatfarmerforce.nff.sync';

/// Asks the phone to sync now and then while the app is closed. The phone
/// decides when: about every 15 minutes at best, on iOS much less often.
Future<void> planBackgroundSync() async {
  try {
    await Workmanager().initialize(backgroundSync);
    await Workmanager().registerPeriodicTask(
      _task,
      _task,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } on Object catch (e) {
    // The app syncs when it is open, so this is only a pity.
    debugPrint('Background sync: ${e.runtimeType}');
  }
}

/// Runs without any page, in its own part of the app.
@pragma('vm:entry-point')
void backgroundSync() => Workmanager().executeTask((_, _) async {
  final AppDatabase db = AppDatabase();
  final OutboxSyncService sync = OutboxSyncService(
    db: db,
    server: SupabaseServer(
      address: () => savedServerAddress(db.syncDao),
      sessions: const SafeSessionStore(),
    ),
    network: PhoneNetwork(),
    photos: PhotoFiles(),
    before: () => FarmsWithoutSamples(db.farmsDao, db.settingsDao).watchAll().first,
  );
  try {
    await sync.sync();
    // The weather message of the next day needs a new forecast too.
    await WeatherNotices(
      notes: db.settingsDao,
      settings: LocalSettingsRepository(db),
      farms: LocalFarmsRepository(db.farmsDao),
      weather: OpenMeteoWeatherRepository(db.settingsDao, db.weatherDao),
      sender: PhoneNotices(),
    ).refresh();
  } finally {
    await sync.close();
    await db.close();
  }
  return true;
});
