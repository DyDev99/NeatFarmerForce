import 'package:equatable/equatable.dart';

/// What the farmer may want to know about sending and getting data.
class SyncState extends Equatable {
  const SyncState({
    this.online = true,
    this.syncing = false,
    this.hasAccount = false,
    this.connected = false,
    this.waiting = 0,
    this.failed = false,
    this.photosWaitForWifi = false,
    this.lastSync,
    this.settingsRead = 0,
  });

  /// The server answered the last time we asked. True until we know better.
  final bool online;
  final bool syncing;

  /// Someone is signed in on this phone. A guest has nothing to send.
  final bool hasAccount;

  /// The server knows this person, so data can be sent.
  final bool connected;

  /// Farms, records, jobs and photos that are only on this phone.
  final int waiting;

  /// At least one of them was tried and did not get through.
  final bool failed;
  final bool photosWaitForWifi;
  final DateTime? lastSync;

  /// Goes up when settings or the profile came from another phone.
  final int settingsRead;

  SyncState copyWith({
    bool? online,
    bool? syncing,
    bool? hasAccount,
    bool? connected,
    int? waiting,
    bool? failed,
    bool? photosWaitForWifi,
    DateTime? Function()? lastSync,
    int? settingsRead,
  }) => SyncState(
    online: online ?? this.online,
    syncing: syncing ?? this.syncing,
    hasAccount: hasAccount ?? this.hasAccount,
    connected: connected ?? this.connected,
    waiting: waiting ?? this.waiting,
    failed: failed ?? this.failed,
    photosWaitForWifi: photosWaitForWifi ?? this.photosWaitForWifi,
    lastSync: lastSync == null ? this.lastSync : lastSync(),
    settingsRead: settingsRead ?? this.settingsRead,
  );

  @override
  List<Object?> get props => <Object?>[
    online,
    syncing,
    hasAccount,
    connected,
    waiting,
    failed,
    photosWaitForWifi,
    lastSync,
    settingsRead,
  ];
}

/// Sends what changed on this phone and gets what changed elsewhere. Pages
/// never wait for it.
abstract interface class SyncService {
  SyncState get state;
  Stream<SyncState> get changes;

  /// Watches for changes and for the internet from now on.
  Future<void> start();

  /// One round. Does nothing bad when it is called twice or without internet.
  /// With [retryNow] waiting times of earlier failures are forgotten.
  Future<void> sync({bool retryNow = false});

  /// Asks the server, because a network alone says little. At most 15 seconds.
  Future<bool> checkOnline();

  /// Lets the server know the person who just signed in with Google. False
  /// when that did not work; the app goes on without it.
  Future<bool> connect({required String idToken, String? accessToken});

  /// Forgets how to speak for the person who signs out.
  Future<void> disconnect();

  Future<void> close();
}
