import 'package:drift/drift.dart' show Value;

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/database/synced_table.dart';
import 'package:nff_farmer_app/core/utilities/new_id.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/sync/data/local/outbox_table.dart';
import 'package:nff_farmer_app/features/sync/data/local/sync_dao.dart';

/// Keeps the accounts of this phone. Each account has its own farms.
class LocalAccountRepository implements AccountRepository {
  LocalAccountRepository(this._db);

  static const String _guest = 'guest.started';

  final AppDatabase _db;

  static String _digits(String s) => s.replaceAll(RegExp('[^0-9]'), '');

  static Account _read(AccountRow r) => Account(
    name: r.name,
    phone: r.phone,
    email: r.email,
    placeCode: r.placeCode,
    sharedWith: <String>{
      for (final String id in r.sharedWith.split(','))
        if (id.isNotEmpty) id,
    },
  );

  Future<AccountRow?> _row(bool Function(AccountRow) test) async {
    for (final AccountRow r in await _db.select(_db.accountRows).get()) {
      if (test(r)) {
        return r;
      }
    }
    return null;
  }

  Future<AccountRow?> _sameAs(Account a) => _row(
    (AccountRow r) => a.phone.isEmpty
        ? a.email.isNotEmpty && r.email == a.email
        : _digits(r.phone) == _digits(a.phone),
  );

  @override
  Future<Account?> current() async {
    final String owner = await _db.settingsDao.owner();
    final AccountRow? row = await _row((AccountRow r) => r.id == owner);
    return row == null ? null : _read(row);
  }

  @override
  Future<Account?> findByEmail(String email) async {
    final AccountRow? row = await _row((AccountRow r) => r.email == email);
    return row == null ? null : _read(row);
  }

  @override
  Future<Account?> find(String phone) async {
    final AccountRow? row = await _row(
      (AccountRow r) => r.phone.isNotEmpty && _digits(r.phone) == _digits(phone),
    );
    return row == null ? null : _read(row);
  }

  /// Any six numbers, until an SMS service is connected.
  @override
  Future<bool> checkCode(String phone, String code) async => RegExp(r'^\d{6}$').hasMatch(code);

  @override
  Future<void> save(Account a) => _db.transaction(() async {
    final AccountRow? known = await _sameAs(a);
    final String owner = await _db.settingsDao.owner();
    final String id = known?.id ?? newId();
    await _db
        .into(_db.accountRows)
        .insertOnConflictUpdate(
          AccountRowsCompanion.insert(
            id: id,
            name: a.name,
            phone: Value<String>(a.phone),
            email: Value<String>(a.email),
            placeCode: Value<String>(a.placeCode),
            sharedWith: Value<String>(a.sharedWith.join(',')),
            remoteId: known == null
                ? const Value<String?>.absent()
                : Value<String?>(known.remoteId),
          ),
        );
    if (owner == guestOwner) {
      await _db.syncDao.giveGuestDataTo(id);
    }
    if (owner != id) {
      await _db.settingsDao.setOwner(id);
      // The place of the last person is not the place of this one.
      if (owner != guestOwner) {
        await _forgetPlace();
      }
    }
    // A new account says nothing yet: the server may know more about it than
    // this phone. Only a change of the farmer is sent.
    if (known != null && _read(known) != a) {
      await _db.syncDao.enqueue(SyncEntity.settings, SyncDao.profile, owner: id);
    }
  });

  Future<void> _forgetPlace() => _db.settingsDao.forget(const <String>['weather.place']);

  /// The farms stay on the phone, hidden until the same person comes back.
  @override
  Future<void> signOut() => _db.transaction(() async {
    await _db.settingsDao.setOwner(guestOwner);
    await _db.settingsDao.forget(const <String>[_guest]);
    await _forgetPlace();
  });

  @override
  Future<bool> isGuest() async => await _db.settingsDao.read(_guest) == 'true';

  @override
  Future<void> startAsGuest() => _db.settingsDao.writeAll(const <String, String>{_guest: 'true'});
}
