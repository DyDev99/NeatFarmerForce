import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';

/// The signed in person. Null while someone only looks around.
class AccountCubit extends Cubit<Account?> {
  AccountCubit(this._repository, this._google) : super(null);

  final AccountRepository _repository;
  final GoogleAccounts _google;

  Future<void> load() async => emit(await _repository.current());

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

  Future<void> signOut() async {
    final bool withGoogle = state?.email.isNotEmpty ?? false;
    await _repository.signOut();
    emit(null);
    if (withGoogle) {
      await _google.signOut();
    }
  }
}
