import 'package:nff_farmer_app/core/utilities/app_keys.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_dao.dart';
import 'package:nff_farmer_app/features/sync/data/supabase_server.dart';

/// Reads the address that the build put into the app. Remembers it for the
/// background work, which cannot ask the app.
Future<ServerAddress?> appServerAddress(SyncDao dao) async {
  final (String host, String key) = await AppKeys.server();
  if (host.isEmpty || key.isEmpty) {
    return null;
  }
  if (await dao.noted('server.host') != host || await dao.noted('server.key') != key) {
    await dao.note('server.host', host);
    await dao.note('server.key', key);
  }
  return (host: host, key: key);
}

Future<ServerAddress?> savedServerAddress(SyncDao dao) async {
  final String? host = await dao.noted('server.host');
  final String? key = await dao.noted('server.key');
  return host == null || key == null ? null : (host: host, key: key);
}
