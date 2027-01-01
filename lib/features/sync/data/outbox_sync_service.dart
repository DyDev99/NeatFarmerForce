import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/photos/data/photo_files.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_dao.dart';
import 'package:nff_farmer_app/features/sync/domain/network.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_server.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

/// Sends the outbox, then reads what is new, then moves photos.
///
/// A change leaves the outbox only after the server said that it has it. If
/// the internet stops anywhere, the next round begins with what is left, and
/// sending something twice does no harm.
class OutboxSyncService implements SyncService {
  OutboxSyncService({
    required this._db,
    required this._server,
    required this._network,
    required this._photos,
    this.before,
    this.afterChange = const Duration(seconds: 1),
    math.Random? random,
  }) : _random = random ?? math.Random();

  final AppDatabase _db;
  final SyncServer _server;
  final Network _network;
  final PhotoFiles _photos;
  final math.Random _random;

  /// Has to be done before anything is sent.
  final Future<void> Function()? before;

  /// How long to wait after a change, so that a few changes go together.
  final Duration afterChange;

  static const int _batch = 20;
  static const int _page = 200;

  /// Reading begins a little before the last row, because the server may have
  /// finished an older one later.
  static const Duration _overlap = Duration(minutes: 2);

  /// The longest step is a photo of 90 seconds.
  static const Duration _lockFor = Duration(seconds: 120);

  static const List<Duration> _waits = <Duration>[
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
    Duration(hours: 1),
  ];

  final String _me = newId();
  final StreamController<SyncState> _changes = StreamController<SyncState>.broadcast();
  final List<StreamSubscription<Object?>> _watching = <StreamSubscription<Object?>>[];
  SyncState _state = const SyncState();
  Future<void>? _running;
  bool _again = false;
  bool _closed = false;
  int _failures = 0;
  Timer? _timer;
  Timer? _soon;
  String? _seenOwner;
  int _seenChange = 0;
  int _waitingRows = 0;
  int _waitingPhotos = 0;

  @override
  SyncState get state => _state;

  @override
  Stream<SyncState> get changes => _changes.stream;

  void _put(SyncState next) {
    if (!_closed && next != _state) {
      _state = next;
      _changes.add(next);
    }
  }

  /// A small random part keeps many phones from calling at the same moment.
  Duration _waitAfter(int tries) =>
      _waits[math.min(tries, _waits.length - 1)] * (.9 + _random.nextDouble() * .2);

  // ------------------------------------------------------------ when to sync

  @override
  Future<void> start() async {
    _watching
      ..add(
        _db.syncDao.watchWaiting().listen((OutboxCount count) {
          _waitingRows = count.waiting;
          _put(_state.copyWith(waiting: _waitingRows + _waitingPhotos, failed: count.failed));
          final bool isNew = count.owner != _seenOwner || count.lastId > _seenChange;
          _seenOwner = count.owner;
          _seenChange = count.lastId;
          if (isNew) {
            _soon?.cancel();
            _soon = Timer(afterChange, () => unawaited(sync()));
          }
        }, onError: (Object _) {}),
      )
      ..add(
        _db.photosDao.watchNotUploaded().listen((int n) {
          _waitingPhotos = n;
          _put(_state.copyWith(waiting: _waitingRows + _waitingPhotos));
        }, onError: (Object _) {}),
      )
      ..add(
        _network.changes.listen((NetworkKind kind) {
          if (kind == NetworkKind.none) {
            _put(_state.copyWith(online: false));
          }
          // Also after "none": iOS can say that by mistake when the app starts,
          // and a round looks for itself, now and again later.
          unawaited(sync(retryNow: kind != NetworkKind.none));
        }, onError: (Object _) {}),
      );
  }

  @override
  Future<void> sync({bool retryNow = false}) {
    if (_closed) {
      return Future<void>.value();
    }
    if (retryNow) {
      _failures = 0;
    }
    final Future<void>? running = _running;
    if (running != null) {
      // Only one at a time. Another round follows for what changed meanwhile.
      _again = true;
      return running;
    }
    return _running = _rounds(retryNow: retryNow).whenComplete(() => _running = null);
  }

  Future<void> _rounds({required bool retryNow}) async {
    bool retry = retryNow;
    do {
      _again = false;
      try {
        await _round(retryNow: retry);
      } on Object catch (e) {
        // Only the kind of problem: the rest could hold the farmer's data.
        debugPrint('Sync: ${e is ServerRefused ? e : e.runtimeType}');
        _failures++;
      }
      retry = false;
    } while (_again && !_closed && _failures == 0);
    _put(_state.copyWith(syncing: false));
    await _planNext();
  }

  Future<void> _planNext() async {
    _timer?.cancel();
    if (_closed || _state.waiting == 0 && _failures == 0) {
      return;
    }
    Duration? wait;
    if (_failures > 0) {
      wait = _waitAfter(_failures - 1);
    } else if (_state.connected) {
      final DateTime? next = await _db.syncDao.nextTry(await _db.settingsDao.owner());
      wait = next?.difference(DateTime.now());
    }
    if (wait != null && !_closed) {
      _timer = Timer(wait < _waits.first ? _waits.first : wait, () => unawaited(sync()));
    }
  }

  @override
  Future<bool> checkOnline() async {
    final bool online =
        await _network.now() != NetworkKind.none && !_closed && await _server.reachable();
    _put(_state.copyWith(online: online));
    return online;
  }

  // --------------------------------------------------------------- one round

  Future<void> _round({required bool retryNow}) async {
    await before?.call();
    final String owner = await _db.settingsDao.owner();
    _put(_state.copyWith(hasAccount: owner != guestOwner));
    if (!await checkOnline()) {
      _failures++;
      return;
    }
    if (owner == guestOwner) {
      _failures = 0;
      _put(_state.copyWith(connected: false, lastSync: () => null));
      return;
    }
    if (!await _keepLock()) {
      // The background work is busy. Look again when it must be done.
      _failures++;
      return;
    }
    try {
      _put(_state.copyWith(syncing: true, lastSync: await _lastSync(owner)));
      if (!await _isKnown(owner)) {
        _failures = 0;
        _put(_state.copyWith(connected: false));
        return;
      }
      _put(_state.copyWith(connected: true));
      if (retryNow) {
        await _db.syncDao.retryNow(owner);
      }
      await _push(owner);
      await _pull(owner);
      // Settings that the server did not have yet.
      await _push(owner);
      await _db.syncDao.note('last.$owner', '${DateTime.now().millisecondsSinceEpoch}');
      _put(_state.copyWith(lastSync: await _lastSync(owner)));
      await _movePhotos(owner);
      _failures = 0;
    } on ServerUnreachable {
      _put(_state.copyWith(online: false));
      rethrow;
    } finally {
      await _db.syncDao.unlock(_me);
    }
  }

  Future<DateTime? Function()> _lastSync(String owner) async {
    final int? at = int.tryParse(await _db.syncDao.noted('last.$owner') ?? '');
    return () => at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// Called before each step, so that the lock outlives only a crash.
  Future<bool> _keepLock() => _db.syncDao.lock(_me, DateTime.now().add(_lockFor));

  /// True when the server speaks with the same user as before. The farms of
  /// one person never go to the user of another.
  Future<bool> _isKnown(String owner) async {
    final String? user = await _server.userOf(owner);
    return user != null && await _db.syncDao.rememberUser(owner, user);
  }

  // -------------------------------------------------------------------- push

  Future<void> _push(String owner) async {
    final String device = await _db.syncDao.deviceId();
    while (!_closed) {
      final DateTime now = DateTime.now();
      final List<OutboxRow> rows = await _db.syncDao.due(owner, now, limit: _batch);
      if (rows.isEmpty) {
        return;
      }
      await _keepLock();
      final List<Answer> answers;
      try {
        answers = await _server.push(owner, <Change>[
          for (final OutboxRow r in rows)
            (
              entity: r.entity.name,
              id: r.entityId,
              action: r.action.name,
              device: device,
              seq: r.id,
              age: now.isBefore(r.createdAt) ? Duration.zero : now.difference(r.createdAt),
              data: jsonDecode(r.payload) as JsonRow,
            ),
        ]);
      } on Object catch (e) {
        for (final OutboxRow r in rows) {
          await _putOff(r, e is ServerRefused ? '${e.status}' : 'network');
        }
        rethrow;
      }
      for (final (int i, Answer a) in answers.indexed) {
        a.ok
            ? await _db.syncDao.confirm(rows[i], a.row)
            : await _putOff(rows[i], a.code ?? 'unknown');
      }
    }
  }

  Future<void> _putOff(OutboxRow row, String error) =>
      _db.syncDao.putOff(row, until: DateTime.now().add(_waitAfter(row.tries)), error: error);

  // -------------------------------------------------------------------- pull

  Future<void> _pull(String owner) async {
    for (final SyncEntity entity in SyncEntity.values) {
      await _pullOne(owner, entity);
    }
  }

  Future<void> _pullOne(String owner, SyncEntity entity) async {
    final String name = 'cursor.$owner.${entity.name}';
    final String? kept = await _db.syncDao.noted(name);
    Cursor? from = kept == null
        ? null
        : (updatedAt: DateTime.parse(kept).subtract(_overlap).toUtc().toIso8601String(), id: null);
    final Set<String> seen = <String>{};
    while (!_closed) {
      await _keepLock();
      final List<JsonRow> rows = await _server.pull(owner, entity.name, from: from, limit: _page);
      // An empty answer means "nothing new". It never removes anything here.
      if (rows.isNotEmpty) {
        final List<JsonRow> orphans = await _db.syncDao.applyAll(owner, entity, rows);
        if (orphans.isNotEmpty && entity != SyncEntity.farms) {
          // Their farm arrived on the server after we read the farms.
          await _pullOne(owner, SyncEntity.farms);
          await _db.syncDao.applyAll(owner, entity, orphans);
        }
        seen.addAll(rows.map((JsonRow r) => r['id']! as String));
        final JsonRow last = rows.last;
        from = (updatedAt: last['updated_at']! as String, id: last['id']! as String);
        await _db.syncDao.note(name, from.updatedAt);
        if (entity == SyncEntity.settings) {
          _put(_state.copyWith(settingsRead: _state.settingsRead + 1));
        }
      }
      if (rows.length < _page) {
        break;
      }
    }
    if (entity == SyncEntity.settings && await _db.syncDao.noted('settings.$owner') == null) {
      for (final String id in <String>[SyncDao.appSettings, SyncDao.profile]) {
        if (!seen.contains(id)) {
          await _db.syncDao.enqueue(SyncEntity.settings, id, owner: owner);
        }
      }
      await _db.syncDao.note('settings.$owner', 'sent');
    }
  }

  // ------------------------------------------------------------------ photos

  Future<bool> _mayMovePhotos() async =>
      await _db.settingsDao.read('photosOnWifiOnly') == 'false' ||
      await _network.now() == NetworkKind.wifi;

  /// One photo at a time, and only after all text.
  Future<void> _movePhotos(String owner) async {
    _put(_state.copyWith(photosWaitForWifi: false));
    while (!_closed && !_again) {
      final DateTime now = DateTime.now();
      final PhotoRow? up = await _db.photosDao.nextUpload(owner, now);
      final PhotoRow? photo = up ?? await _db.photosDao.nextDownload(owner, now);
      if (photo == null) {
        return;
      }
      if (!await _mayMovePhotos()) {
        _put(_state.copyWith(photosWaitForWifi: up != null));
        return;
      }
      await _keepLock();
      try {
        await (up == null ? _download(owner, photo) : _upload(owner, photo));
      } on Object {
        await _later(photo);
        rethrow;
      }
    }
  }

  Future<void> _later(PhotoRow photo) => _db.photosDao.change(
    photo.id,
    PhotoRowsCompanion(
      tries: Value<int>(photo.tries + 1),
      nextTryAt: Value<DateTime?>(DateTime.now().add(_waitAfter(photo.tries))),
    ),
  );

  static const PhotoRowsCompanion _done = PhotoRowsCompanion(
    onPhone: Value<bool>(true),
    uploaded: Value<bool>(true),
    tries: Value<int>(0),
    nextTryAt: Value<DateTime?>(null),
  );

  Future<void> _upload(String owner, PhotoRow photo) async {
    final Uint8List? bytes = await _photos.read(photo.id);
    if (bytes == null) {
      // The file is gone from the phone. Perhaps the server has it.
      await _db.photosDao.change(photo.id, const PhotoRowsCompanion(onPhone: Value<bool>(false)));
      return;
    }
    await _server.uploadPhoto(owner, photo.id, bytes);
    await _db.photosDao.change(photo.id, _done);
  }

  Future<void> _download(String owner, PhotoRow photo) async {
    final Uint8List? bytes = await _server.downloadPhoto(owner, photo.id);
    if (bytes == null) {
      // The other phone has not sent it yet.
      await _later(photo);
      return;
    }
    await _photos.write(photo.id, bytes);
    await _db.photosDao.change(photo.id, _done);
  }

  // ----------------------------------------------------------------- account

  @override
  Future<bool> connect({required String idToken, String? accessToken}) async {
    final String owner = await _db.settingsDao.owner();
    if (owner == guestOwner) {
      return false;
    }
    try {
      final String user = await _server.signIn(owner, idToken: idToken, accessToken: accessToken);
      if (!await _db.syncDao.rememberUser(owner, user)) {
        await _server.signOut(owner);
        return false;
      }
      unawaited(sync(retryNow: true));
      return true;
    } on Object catch (e) {
      debugPrint('Sync sign in: ${e is ServerRefused ? e : e.runtimeType}');
      return false;
    }
  }

  @override
  Future<void> disconnect() async {
    final String owner = await _db.settingsDao.owner();
    if (owner != guestOwner) {
      unawaited(_server.signOut(owner).catchError((Object _) {}));
    }
  }

  Future<void>? _closing;

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _closed = true;
    _timer?.cancel();
    _soon?.cancel();
    for (final StreamSubscription<Object?> s in _watching) {
      await s.cancel();
    }
    await _running;
    await _changes.close();
  }
}
