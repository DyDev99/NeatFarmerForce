import 'package:nff_farmer_app/features/account/data/mock_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/settings/data/local/settings_dao.dart';

/// Keeps the account on the phone. Codes are still checked by the mock until
/// there is a server.
class LocalAccountRepository implements AccountRepository {
  LocalAccountRepository(this._dao);

  final SettingsDao _dao;
  final MockAccountRepository _server = MockAccountRepository();

  @override
  Future<Account?> current() async {
    final Map<String, String> v = await _dao.readAll();
    return v['account.signedIn'] == 'true' ? _read(v) : null;
  }

  Account? _read(Map<String, String> v) {
    final String phone = v['account.phone'] ?? '';
    final String email = v['account.email'] ?? '';
    return phone.isEmpty && email.isEmpty
        ? null
        : Account(
            name: v['account.name'] ?? '',
            phone: phone,
            email: email,
            placeCode: v['account.placeCode'] ?? '',
            sharedWith: <String>{
              for (final String id in (v['account.sharedWith'] ?? '').split(','))
                if (id.isNotEmpty) id,
            },
          );
  }

  @override
  Future<Account?> findByEmail(String email) async {
    final Account? saved = _read(await _dao.readAll());
    return saved?.email == email ? saved : null;
  }

  @override
  Future<Account?> find(String phone) async {
    String digits(String s) => s.replaceAll(RegExp('[^0-9]'), '');
    final Account? saved = _read(await _dao.readAll());
    return saved != null && digits(saved.phone) == digits(phone) ? saved : _server.find(phone);
  }

  @override
  Future<bool> checkCode(String phone, String code) => _server.checkCode(phone, code);

  @override
  Future<void> save(Account a) => _dao.writeAll(<String, String>{
    'account.signedIn': 'true',
    'account.name': a.name,
    'account.phone': a.phone,
    'account.email': a.email,
    'account.placeCode': a.placeCode,
    'account.sharedWith': a.sharedWith.join(','),
  });

  @override
  Future<void> signOut() => _dao.writeAll(<String, String>{'account.signedIn': 'false'});
}
