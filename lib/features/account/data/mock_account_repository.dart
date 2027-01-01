import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';

/// Knows one sample number, 12 345 678, and accepts any six digits as a code.
/// A real sign in needs a server that sends text messages.
class MockAccountRepository implements AccountRepository {
  MockAccountRepository({this.latency = AppConstants.mockLatency});

  static const Account sample = Account(
    name: 'Sok',
    phone: '12 345 678',
    placeCode: '21',
    sharedWith: <String>{'family', 'worker'},
  );

  final Duration latency;
  final Map<String, Account> _known = <String, Account>{_key(sample): sample};
  Account? _current;
  bool _guest = false;

  static String _digits(String phone) => phone.replaceAll(RegExp('[^0-9]'), '');

  static String _key(Account a) => a.phone.isEmpty ? a.email : _digits(a.phone);

  @override
  Future<Account?> current() async => _current;

  @override
  Future<Account?> find(String phone) async {
    await Future<void>.delayed(latency);
    return _known[_digits(phone)];
  }

  @override
  Future<Account?> findByEmail(String email) async => _known[email];

  @override
  Future<bool> checkCode(String phone, String code) async {
    await Future<void>.delayed(latency);
    return RegExp(r'^\d{6}$').hasMatch(code);
  }

  @override
  Future<void> save(Account account) async {
    _known[_key(account)] = account;
    _current = account;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _guest = false;
  }

  @override
  Future<bool> isGuest() async => _guest;

  @override
  Future<void> startAsGuest() async => _guest = true;
}
