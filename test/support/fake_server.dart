import 'dart:async';
import 'dart:typed_data';

import 'package:nff_farmer_app/features/sync/domain/network.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_server.dart';

typedef JsonRow = Map<String, Object?>;

/// A server in memory with the rules of `supabase/migrations`. Those rules
/// have their own tests in `supabase/tests`.
class FakeServer implements SyncServer {
  bool online = true;

  /// Which person uses which account. Without an entry: not signed in.
  final Map<String, String> users = <String, String>{};

  /// user > entity > id > row.
  final Map<String, Map<String, Map<String, JsonRow>>> data =
      <String, Map<String, Map<String, JsonRow>>>{};
  final Map<String, Uint8List> photos = <String, Uint8List>{};
  final List<String> log = <String>[];

  /// The connection breaks after this many more changes are written, before
  /// the phone hears about them.
  int? breakAfter;

  /// Ids that the server says no to.
  final Set<String> refused = <String>{};
  DateTime _clock = DateTime.now();
  int running = 0;
  int mostRunning = 0;

  DateTime _tick() {
    final DateTime now = DateTime.now();
    _clock = now.isAfter(_clock) ? now : _clock.add(const Duration(microseconds: 1));
    return _clock;
  }

  Map<String, JsonRow> rows(String user, String entity) => data
      .putIfAbsent(user, () => <String, Map<String, JsonRow>>{})
      .putIfAbsent(entity, () => <String, JsonRow>{});

  String _user(String account) => users[account] ?? (throw const ServerRefused(401));

  Future<T> _call<T>(String what, FutureOr<T> Function() work) async {
    log.add(what);
    running++;
    mostRunning = running > mostRunning ? running : mostRunning;
    await Future<void>.delayed(Duration.zero);
    running--;
    if (!online) {
      throw const ServerUnreachable();
    }
    return work();
  }

  @override
  Future<bool> reachable() async => online;

  @override
  Future<String> signIn(String account, {required String idToken, String? accessToken}) =>
      _call('signIn', () => users[account] = idToken);

  @override
  Future<String?> userOf(String account) async => users[account];

  @override
  Future<void> signOut(String account) async => users.remove(account);

  @override
  Future<List<Answer>> push(String account, List<Change> changes) =>
      _call('push ${changes.length}', () {
        final String user = _user(account);
        final List<Answer> answers = <Answer>[];
        for (final Change c in changes) {
          if (breakAfter == 0) {
            breakAfter = null;
            online = false;
            throw const ServerUnreachable();
          }
          answers.add(_write(user, c));
          breakAfter = breakAfter == null ? null : breakAfter! - 1;
        }
        return answers;
      });

  Answer _write(String user, Change c) {
    if (refused.contains(c.id)) {
      return (ok: false, code: '23514', row: null);
    }
    final Map<String, JsonRow> table = rows(user, c.entity);
    final DateTime made = DateTime.now().subtract(c.age);
    bool newer(JsonRow old) {
      if (old['device'] == c.device) {
        return c.seq >= (old['seq']! as int);
      }
      final DateTime then = DateTime.parse(old['changed_at']! as String);
      return then.isBefore(made) || (!then.isAfter(made) && old['deleted_at'] == null);
    }

    final JsonRow? old = table[c.id];
    String stamp(DateTime t) => t.toUtc().toIso8601String();
    void children(bool Function(JsonRow) test, String? deletedAt) {
      for (final String e in <String>['records', 'jobs', 'photos']) {
        for (final JsonRow r in rows(user, e).values) {
          if (r['farm_id'] == c.id && test(r)) {
            r['deleted_at'] = deletedAt;
            r['updated_at'] = stamp(_tick());
          }
        }
      }
    }

    if (c.action == 'remove') {
      if (old != null && old['deleted_at'] == null && newer(old)) {
        final String gone = stamp(_tick());
        old.addAll(<String, Object?>{
          'deleted_at': gone,
          'changed_at': stamp(made),
          'device': c.device,
          'seq': c.seq,
          'updated_at': gone,
        });
        children((JsonRow r) => r['deleted_at'] == null, gone);
      }
      return (ok: true, code: null, row: old == null ? null : JsonRow.of(old));
    }
    final Object? farm = c.data['farm_id'];
    final JsonRow? parent = farm == null ? null : rows(user, 'farms')[farm];
    if (farm != null && parent == null) {
      return (ok: false, code: '23503', row: null);
    }
    final bool onlyAdds = c.entity == 'records' || c.entity == 'photos';
    final bool wins = old == null || (!onlyAdds && newer(old));
    if (wins) {
      final Object? gone = old?['deleted_at'];
      table[c.id] = <String, Object?>{
        'id': c.id,
        ...c.data,
        'changed_at': stamp(made),
        'device': c.device,
        'seq': c.seq,
        'updated_at': stamp(_tick()),
        'deleted_at': parent?['deleted_at'],
      };
      if (gone != null) {
        children((JsonRow r) => r['deleted_at'] == gone, null);
      }
    }
    return (ok: true, code: null, row: JsonRow.of(table[c.id]!));
  }

  @override
  Future<List<JsonRow>> pull(
    String account,
    String entity, {
    required Cursor? from,
    required int limit,
  }) => _call('pull $entity', () {
    String key(JsonRow r) => '${r['updated_at']}|${r['id']}';
    final List<JsonRow> all = rows(_user(account), entity).values.toList()
      ..sort((JsonRow a, JsonRow b) => key(a).compareTo(key(b)));
    return all
        .where(
          (JsonRow r) =>
              from == null ||
              (from.id == null
                  ? (r['updated_at']! as String).compareTo(from.updatedAt) >= 0
                  : key(r).compareTo('${from.updatedAt}|${from.id}') > 0),
        )
        .take(limit)
        .map(JsonRow.of)
        .toList();
  });

  @override
  Future<void> uploadPhoto(String account, String id, Uint8List bytes) =>
      _call('upload', () => photos['${_user(account)}/$id'] = bytes);

  @override
  Future<Uint8List?> downloadPhoto(String account, String id) =>
      _call('download', () => photos['${_user(account)}/$id']);
}

class FakeNetwork implements Network {
  FakeNetwork([this.kind = NetworkKind.wifi]);

  NetworkKind kind;
  final StreamController<NetworkKind> _changes = StreamController<NetworkKind>.broadcast();

  void become(NetworkKind next) {
    kind = next;
    _changes.add(next);
  }

  @override
  Future<NetworkKind> now() async => kind;

  @override
  Stream<NetworkKind> get changes => _changes.stream;
}
