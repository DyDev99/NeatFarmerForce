import 'dart:typed_data';

/// The server did not answer in time, or there is no way to it.
class ServerUnreachable implements Exception {
  const ServerUnreachable();
}

/// The server answered, but said no. Holds no data of the farmer.
class ServerRefused implements Exception {
  const ServerRefused(this.status);

  final int status;

  @override
  String toString() => 'ServerRefused($status)';
}

/// One change for the server. [seq] is its place in the outbox of [device]: the
/// server uses it to put the changes of one phone in order.
typedef Change = ({
  String entity,
  String id,
  String action,
  Duration age,
  String device,
  int seq,
  Map<String, Object?> data,
});

/// What the server says to one change: the row as it is there now, or a code.
typedef Answer = ({bool ok, String? code, Map<String, Object?>? row});

/// How far we have read one table: the server time and id of the last row.
typedef Cursor = ({String updatedAt, String? id});

/// Everything the sync needs from a server. [account] is the account on this
/// phone; the server finds the user from its session.
///
/// Every call throws [ServerUnreachable] or [ServerRefused] when it fails.
abstract interface class SyncServer {
  /// Never throws.
  Future<bool> reachable();

  /// Gives the id of the user on the server.
  Future<String> signIn(String account, {required String idToken, String? accessToken});

  /// Null when this account has to sign in again.
  Future<String?> userOf(String account);

  Future<void> signOut(String account);

  /// One answer for each change, in the same order.
  Future<List<Answer>> push(String account, List<Change> changes);

  /// Rows at or after [from], the oldest change first.
  Future<List<Map<String, Object?>>> pull(
    String account,
    String entity, {
    required Cursor? from,
    required int limit,
  });

  Future<void> uploadPhoto(String account, String id, Uint8List bytes);

  /// Null when the photo is not there yet.
  Future<Uint8List?> downloadPhoto(String account, String id);
}
