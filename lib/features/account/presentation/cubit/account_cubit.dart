import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

/// The signed in person. Null while someone only looks around.
class AccountCubit extends Cubit<Account?> {
  AccountCubit(this._repository, this._google, this._sync) : super(null);

  final AccountRepository _repository;
  final GoogleAccounts _google;
  final SyncService _sync;

  Future<void>? _loading;

  /// True when this person chose to go on without an account.
  bool isGuest = false;

  /// Ends when it is known who uses the phone. Needs no internet.
  Future<void> get ready => _loading ??= load();

  Future<void> load() => _loading = _load();

  Future<void> _load() async {
    isGuest = await _repository.isGuest();
    emit(await _repository.current());
  }

  /// Everything works without an account. It can be made later.
  Future<void> lookAround() async {
    await _repository.startAsGuest();
    isGuest = true;
  }

  Future<void> save(Account account) async {
    await _repository.save(account);
    emit(account);
  }

  Future<void> toggleGuest(FarmGuest guest) async {
    final Account? account = state;
    if (account == null) {
      return;
    }
    final Set<String> shared = <String>{...account.sharedWith};
    if (!shared.remove(guest.name)) {
      shared.add(guest.name);
    }
    await save(account.copyWith(sharedWith: shared));
  }

  /// Asks Google again, for an account that the server does not know yet.
  /// Null when it worked or was closed, else the reason.
  Future<String?> connect() async {
    final Account? account = state;
    if (account == null || account.email.isEmpty) {
      return 'Sign in with Google to save online.';
    }
    try {
      final GooglePerson? person = await _google.choose();
      if (person == null) {
        return null;
      }
      if (person.email != account.email) {
        return 'This is another Google account. Choose the same one.';
      }
      final String? token = person.idToken;
      if (token != null && await _sync.connect(idToken: token, accessToken: person.accessToken)) {
        return null;
      }
      return 'Saving online does not work yet. Your farms stay on this phone.';
    } on GoogleSignInFailure catch (e) {
      return e.problem.message;
    }
  }

  Future<void> signOut() async {
    final bool withGoogle = state?.email.isNotEmpty ?? false;
    await _sync.disconnect();
    await _repository.signOut();
    isGuest = false;
    emit(null);
    if (withGoogle) {
      await _google.signOut();
    }
  }
}
