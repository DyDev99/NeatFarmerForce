import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/farms/domain/farms_repository.dart';
import 'package:nff_farmer_app/features/sync/data/mock_sync_service.dart';
import 'package:nff_farmer_app/features/sync/data/outbox_sync_service.dart';
import 'package:nff_farmer_app/features/sync/data/phone_network.dart';
import 'package:nff_farmer_app/features/sync/data/server_address.dart';
import 'package:nff_farmer_app/features/sync/data/session_store.dart';
import 'package:nff_farmer_app/features/sync/data/supabase_server.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';

class SyncModule implements FeatureModule {
  const SyncModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<SyncService>(() {
        if (mode == DataMode.mock) {
          return MockSyncService();
        }
        final AppDatabase db = locator();
        return OutboxSyncService(
          db: db,
          server: SupabaseServer(
            address: () => appServerAddress(db.syncDao),
            sessions: const SafeSessionStore(),
          ),
          network: PhoneNetwork(),
          photos: locator(),
          // Old sample farms go away before anything is sent.
          before: () => locator<FarmsRepository>().watchAll().first,
        );
      }, dispose: (SyncService s) => s.close())
      ..registerFactory<SyncCubit>(() => SyncCubit(locator()));
  }
}
