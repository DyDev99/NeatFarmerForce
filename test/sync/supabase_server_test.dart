import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:nff_farmer_app/features/sync/data/session_store.dart';
import 'package:nff_farmer_app/features/sync/data/supabase_server.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_server.dart';

class _Sessions implements SessionStore {
  final Map<String, String> kept = <String, String>{};

  @override
  Future<String?> read(String account) async => kept[account];

  @override
  Future<void> write(String account, String? session) async =>
      session == null ? kept.remove(account) : kept[account] = session;
}

final Uint8List _jpeg = Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF, 1, 2, 3]);

http.Response _json(Object? body, [int status = 200]) => http.Response(jsonEncode(body), status);

Map<String, Object?> _newSession(String access) => <String, Object?>{
  'access_token': access,
  'refresh_token': 'refresh-$access',
  'expires_in': 3600,
  'user': <String, Object?>{'id': 'user-1'},
};

void main() {
  late _Sessions sessions;

  setUp(() => sessions = _Sessions());

  void signedIn({Duration left = const Duration(hours: 1)}) =>
      sessions.kept['dara'] = jsonEncode(<String, Object?>{
        'access': 'old',
        'refresh': 'refresh-old',
        'user': 'user-1',
        'until': DateTime.now().add(left).millisecondsSinceEpoch,
      });

  SupabaseServer server(Future<http.Response> Function(http.Request) answer, {Duration? wait}) =>
      SupabaseServer(
        address: () async => (host: 'farm.example', key: 'public'),
        sessions: sessions,
        client: MockClient(answer),
        wait: wait ?? const Duration(seconds: 15),
        photoWait: wait ?? const Duration(seconds: 90),
      );

  Matcher refused(int status) =>
      throwsA(isA<ServerRefused>().having((ServerRefused e) => e.status, 'status', status));

  test('a server that never answers is given up', () async {
    signedIn();
    final SupabaseServer s = server(
      (_) => Completer<http.Response>().future,
      wait: const Duration(milliseconds: 20),
    );
    await expectLater(s.push('dara', const <Change>[]), throwsA(isA<ServerUnreachable>()));
    await expectLater(s.downloadPhoto('dara', 'p'), throwsA(isA<ServerUnreachable>()));
    expect(await s.reachable(), isFalse);
  });

  test('no network and the sign in page of a Wi-Fi are both "no internet"', () async {
    signedIn();
    final SupabaseServer none = server((_) async => throw const SocketException('none'));
    final SupabaseServer page = server((_) async => http.Response('<html>Welcome</html>', 200));
    for (final SupabaseServer s in <SupabaseServer>[none, page]) {
      expect(await s.reachable(), isFalse);
      await expectLater(
        s.pull('dara', 'farms', from: null, limit: 10),
        throwsA(isA<ServerUnreachable>()),
      );
    }
  });

  test('an old session is renewed once and kept', () async {
    signedIn(left: Duration.zero);
    final List<String> asked = <String>[];
    final SupabaseServer s = server((http.Request r) async {
      asked.add('${r.url.path} ${r.headers['Authorization']}');
      return r.url.path == '/auth/v1/token' ? _json(_newSession('new')) : _json(<Object?>[]);
    });
    await s.pull('dara', 'farms', from: null, limit: 10);
    await s.pull('dara', 'farms', from: null, limit: 10);
    expect(asked, <String>[
      '/auth/v1/token null',
      '/rest/v1/farms Bearer new',
      '/rest/v1/farms Bearer new',
    ]);
  });

  test('no internet keeps the session, a refused one is forgotten', () async {
    signedIn(left: Duration.zero);
    await expectLater(
      server((_) async => _json(null, 503)).userOf('dara'),
      throwsA(isA<ServerUnreachable>()),
    );
    expect(sessions.kept, contains('dara'));
    expect(await server((_) async => _json(null, 400)).userOf('dara'), isNull);
    expect(sessions.kept, isEmpty);
  });

  test('a photo goes with the signed fields, and never with a secret of ours', () async {
    signedIn();
    final List<http.Request> asked = <http.Request>[];
    final SupabaseServer s = server((http.Request r) async {
      asked.add(r);
      return r.url.host == 'farm.example'
          ? _json(<String, Object?>{
              'cloud_name': 'cloud',
              'fields': <String, Object?>{'public_id': 'nff/user-1/p', 'signature': 'signed'},
            })
          : _json(<String, Object?>{'public_id': 'nff/user-1/p'});
    });
    await s.uploadPhoto('dara', 'p', _jpeg);
    expect('${asked.last.url}', 'https://api.cloudinary.com/v1_1/cloud/image/upload');
    final String form = latin1.decode(asked.last.bodyBytes);
    expect(form, allOf(contains('nff/user-1/p'), contains('signed')));
    // Cloudinary is not told who is signed in at our server.
    expect(asked.last.headers.keys.map((String k) => k.toLowerCase()), isNot(contains('apikey')));
    expect(asked.last.headers, isNot(contains('Authorization')));
  });

  test('what is not a photo, or is too big, is never sent', () async {
    signedIn();
    final SupabaseServer s = server((_) async => fail('nothing may be sent'));
    final Uint8List text = Uint8List.fromList(utf8.encode('<svg onload="x">'));
    final Uint8List big = Uint8List(SupabaseServer.maxPhotoBytes + 1)..setAll(0, _jpeg);
    await expectLater(s.uploadPhoto('dara', 'p', text), refused(415));
    await expectLater(s.uploadPhoto('dara', 'p', big), refused(415));
  });

  test('an upload that Cloudinary refuses or breaks off is not "done"', () async {
    signedIn();
    for (final (int status, Matcher expected) in <(int, Matcher)>[
      (401, refused(401)),
      (500, throwsA(isA<ServerUnreachable>())),
    ]) {
      final SupabaseServer s = server(
        (http.Request r) async => r.url.host == 'farm.example'
            ? _json(<String, Object?>{
                'cloud_name': 'cloud',
                'fields': <String, Object?>{'public_id': 'x'},
              })
            : _json(<String, Object?>{}, status),
      );
      await expectLater(s.uploadPhoto('dara', 'p', _jpeg), expected);
    }
  });

  test('a photo comes back, is missing, or is no photo', () async {
    signedIn();
    Future<Uint8List?> load(http.Response answer, {String host = 'api.cloudinary.com'}) => server(
      (http.Request r) async =>
          r.url.host == 'farm.example' ? _json('https://$host/photo') : answer,
    ).downloadPhoto('dara', 'p');
    expect(await load(http.Response.bytes(_jpeg, 200)), _jpeg);
    expect(await load(http.Response('', 404)), isNull);
    await expectLater(load(http.Response('<html>', 200)), throwsA(isA<ServerUnreachable>()));
    await expectLater(
      load(http.Response.bytes(_jpeg, 200), host: 'other.example'),
      throwsA(isA<ServerUnreachable>()),
    );
  });
}
