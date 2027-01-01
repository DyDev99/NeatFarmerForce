import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:nff_farmer_app/features/sync/data/session_store.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_server.dart';

/// Where the project is. The key is the public one: row level security on the
/// server keeps the data of each farmer apart.
typedef ServerAddress = ({String host, String key});

/// The Supabase project, through its web address, and Cloudinary for photos.
/// `supabase/migrations` makes the tables and the rules.
class SupabaseServer implements SyncServer {
  SupabaseServer({
    required this.address,
    required this.sessions,
    http.Client? client,
    this.wait = const Duration(seconds: 15),
    this.photoWait = const Duration(seconds: 90),
  }) : _client = client ?? http.Client();

  final Future<ServerAddress?> Function() address;
  final SessionStore sessions;
  final http.Client _client;
  final Duration wait;

  /// 200 KB need about a minute on a slow mobile network.
  final Duration photoWait;

  static const String _cloudinary = 'api.cloudinary.com';

  /// The app makes photos of about 200 KB. Much more is a mistake.
  static const int maxPhotoBytes = 1024 * 1024;

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? json,
    String? token,
  }) async {
    final ServerAddress? at = await address();
    if (at == null || at.host.isEmpty || at.key.isEmpty) {
      throw const ServerUnreachable();
    }
    final http.Request request = http.Request(method, Uri.https(at.host, path, query));
    request.headers['apikey'] = at.key;
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (json != null) {
      request.headers['Content-Type'] = 'application/json';
      request.bodyBytes = utf8.encode(jsonEncode(json));
    }
    return _run(request, wait);
  }

  Future<http.Response> _run(http.BaseRequest request, Duration within) async {
    try {
      // Nothing may wait forever, neither for the answer nor inside of it.
      return await _client.send(request).then(http.Response.fromStream).timeout(within);
    } on TimeoutException {
      throw const ServerUnreachable();
    } on IOException {
      throw const ServerUnreachable();
    } on http.ClientException {
      throw const ServerUnreachable();
    }
  }

  static bool _good(http.Response r) => r.statusCode >= 200 && r.statusCode < 300;

  static Object? _json(http.Response r) {
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException {
      // The sign in page of a Wi-Fi answers instead of the server.
      throw const ServerUnreachable();
    }
  }

  static Object? _checked(http.Response r) {
    if (r.statusCode >= 500) {
      throw const ServerUnreachable();
    }
    if (!_good(r)) {
      throw ServerRefused(r.statusCode);
    }
    return _json(r);
  }

  @override
  Future<bool> reachable() async {
    try {
      if (await address() == null) {
        // This build has no server. That is not a problem of the internet.
        return true;
      }
      final http.Response r = await _send('GET', '/auth/v1/health');
      return _good(r) && _json(r) is Map<String, Object?>;
    } on Object {
      return false;
    }
  }

  // ---------------------------------------------------------------- session

  Future<Map<String, Object?>> _keep(String account, Object? answer) async {
    if (answer case <String, Object?>{
      'access_token': final String access,
      'refresh_token': final String refresh,
      'expires_in': final num seconds,
      'user': <String, Object?>{'id': final String user},
    }) {
      final Map<String, Object?> session = <String, Object?>{
        'access': access,
        'refresh': refresh,
        'user': user,
        'until': DateTime.now().add(Duration(seconds: seconds.toInt())).millisecondsSinceEpoch,
      };
      await sessions.write(account, jsonEncode(session));
      return session;
    }
    throw const ServerUnreachable();
  }

  Future<Map<String, Object?>?> _session(String account) async {
    final String? kept = await sessions.read(account);
    if (kept == null) {
      return null;
    }
    final Map<String, Object?> session = jsonDecode(kept) as Map<String, Object?>;
    final DateTime until = DateTime.fromMillisecondsSinceEpoch(session['until']! as int);
    final Duration left = until.difference(DateTime.now());
    // Much too long means that the clock of the phone was changed.
    if (left > const Duration(minutes: 1) && left < const Duration(days: 8)) {
      return session;
    }
    final http.Response answer = await _send(
      'POST',
      '/auth/v1/token',
      query: const <String, String>{'grant_type': 'refresh_token'},
      json: <String, Object?>{'refresh_token': session['refresh']},
    );
    if (const <int>{400, 401, 403}.contains(answer.statusCode)) {
      await sessions.write(account, null);
      return null;
    }
    return _keep(account, _checked(answer));
  }

  Future<String> _token(String account) async {
    final Map<String, Object?>? session = await _session(account);
    if (session == null) {
      throw const ServerRefused(401);
    }
    return session['access']! as String;
  }

  @override
  Future<String> signIn(String account, {required String idToken, String? accessToken}) async {
    final http.Response answer = await _send(
      'POST',
      '/auth/v1/token',
      query: const <String, String>{'grant_type': 'id_token'},
      json: <String, Object?>{
        'provider': 'google',
        'id_token': idToken,
        'access_token': ?accessToken,
      },
    );
    return (await _keep(account, _checked(answer)))['user']! as String;
  }

  @override
  Future<String?> userOf(String account) async => (await _session(account))?['user'] as String?;

  @override
  Future<void> signOut(String account) async {
    final String? kept = await sessions.read(account);
    await sessions.write(account, null);
    if (kept != null) {
      // The farmer does not wait for this, and it may fail without internet.
      final Object? token = (jsonDecode(kept) as Map<String, Object?>)['access'];
      await _send(
        'POST',
        '/auth/v1/logout',
        query: const <String, String>{'scope': 'local'},
        token: token! as String,
      );
    }
  }

  // ------------------------------------------------------------------- rows

  @override
  Future<List<Answer>> push(String account, List<Change> changes) async {
    final Object? answer = _checked(
      await _send(
        'POST',
        '/rest/v1/rpc/push_changes',
        token: await _token(account),
        json: <String, Object?>{
          'changes': <Object?>[
            for (final Change c in changes)
              <String, Object?>{
                'entity': c.entity,
                'id': c.id,
                'action': c.action,
                'age_ms': c.age.inMilliseconds,
                'device': c.device,
                'seq': c.seq,
                'data': c.data,
              },
          ],
        },
      ),
    );
    final List<Object?> answers = answer is List<Object?> ? answer : const <Object?>[];
    if (answers.length != changes.length) {
      throw const ServerUnreachable();
    }
    return <Answer>[
      for (final Map<String, Object?> a in answers.cast<Map<String, Object?>>())
        (ok: a['ok'] == true, code: a['code'] as String?, row: a['row'] as Map<String, Object?>?),
    ];
  }

  @override
  Future<List<Map<String, Object?>>> pull(
    String account,
    String entity, {
    required Cursor? from,
    required int limit,
  }) async {
    final Object? answer = _checked(
      await _send(
        'GET',
        '/rest/v1/$entity',
        token: await _token(account),
        query: <String, String>{
          'select': '*',
          'order': 'updated_at.asc,id.asc',
          'limit': '$limit',
          if (from != null && from.id == null) 'updated_at': 'gte.${from.updatedAt}',
          if (from?.id case final String id)
            'or':
                '(updated_at.gt."${from!.updatedAt}",'
                'and(updated_at.eq."${from.updatedAt}",id.gt."$id"))',
        },
      ),
    );
    if (answer is! List<Object?>) {
      throw const ServerUnreachable();
    }
    return answer.cast<Map<String, Object?>>();
  }

  // ----------------------------------------------------------------- photos

  Future<Object?> _ask(String account, String function, String photo) async => _checked(
    await _send(
      'POST',
      '/rest/v1/rpc/$function',
      token: await _token(account),
      json: <String, Object?>{'photo_id': photo},
    ),
  );

  /// The server signs this one photo, then it goes straight to Cloudinary.
  /// The secret of Cloudinary stays on the server.
  @override
  Future<void> uploadPhoto(String account, String id, Uint8List bytes) async {
    if (!isPhoto(bytes) || bytes.length > maxPhotoBytes) {
      throw const ServerRefused(415);
    }
    final Object? ticket = await _ask(account, 'photo_upload_ticket', id);
    if (ticket case {
      'cloud_name': final String cloud,
      'fields': final Map<String, Object?> fields,
    }) {
      final http.MultipartRequest form =
          http.MultipartRequest('POST', Uri.https(_cloudinary, '/v1_1/$cloud/image/upload'))
            ..fields.addAll(fields.map((String k, Object? v) => MapEntry<String, String>(k, '$v')))
            ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: '$id.jpg'));
      final Object? answer = _checked(await _run(form, photoWait));
      if (answer is! Map<String, Object?> || answer['public_id'] != fields['public_id']) {
        throw const ServerUnreachable();
      }
      return;
    }
    throw const ServerUnreachable();
  }

  @override
  Future<Uint8List?> downloadPhoto(String account, String id) async {
    final Uri link = Uri.parse('${await _ask(account, 'photo_download_link', id)}');
    if (!link.isScheme('https') || link.host != _cloudinary) {
      throw const ServerUnreachable();
    }
    final http.Response answer = await _run(http.Request('GET', link), photoWait);
    if (answer.statusCode == 404) {
      return null;
    }
    if (answer.statusCode >= 400 && answer.statusCode < 500) {
      throw ServerRefused(answer.statusCode);
    }
    // A picture, and not the sign in page of a Wi-Fi.
    if (!_good(answer) || !isPhoto(answer.bodyBytes)) {
      throw const ServerUnreachable();
    }
    return answer.bodyBytes;
  }

  /// JPEG, PNG or WebP, by the first bytes and not by the name.
  static bool isPhoto(Uint8List b) {
    bool has(int at, List<int> what) =>
        b.length >= at + what.length &&
        <int>[for (int i = 0; i < what.length; i++) i].every((int i) => b[at + i] == what[i]);
    return has(0, const <int>[0xFF, 0xD8]) ||
        has(0, const <int>[0x89, 0x50, 0x4E, 0x47]) ||
        (has(0, const <int>[0x52, 0x49, 0x46, 0x46]) &&
            has(8, const <int>[0x57, 0x45, 0x42, 0x50]));
  }
}
