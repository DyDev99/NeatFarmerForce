import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

/// Always online, with nothing to send. Tests give another [state].
class MockSyncService implements SyncService {
  MockSyncService([this.state = const SyncState()]);

  @override
  final SyncState state;

  /// How often someone asked for a round.
  int asked = 0;

  @override
  Stream<SyncState> get changes => const Stream<SyncState>.empty();

  @override
  Future<void> start() async {}

  @override
  Future<void> sync({bool retryNow = false}) async => asked++;

  @override
  Future<bool> checkOnline() async => state.online;

  @override
  Future<bool> connect({required String idToken, String? accessToken}) async => true;

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> close() async {}
}
