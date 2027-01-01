import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

/// Tells the pages how the sync is doing. Nothing in the app waits for it.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._service) : super(_service.state);

  final SyncService _service;
  StreamSubscription<SyncState>? _subscription;

  Future<void> start() async {
    _subscription = _service.changes.listen(emit);
    await _service.start();
    await _service.sync(retryNow: true);
  }

  Future<void> sendNow() => _service.sync(retryNow: true);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
