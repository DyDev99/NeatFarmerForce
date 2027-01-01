import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the sign in of each account in the safe place of the phone.
abstract interface class SessionStore {
  Future<String?> read(String account);

  /// Null forgets it.
  Future<void> write(String account, String? session);
}

class SafeSessionStore implements SessionStore {
  const SafeSessionStore();

  static const FlutterSecureStorage _safe = FlutterSecureStorage(
    // The background work runs while the phone is locked.
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  @override
  Future<String?> read(String account) => _safe.read(key: 'session.$account');

  @override
  Future<void> write(String account, String? session) => session == null
      ? _safe.delete(key: 'session.$account')
      : _safe.write(key: 'session.$account', value: session);
}
