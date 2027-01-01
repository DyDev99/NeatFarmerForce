import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

sealed class SignInEvent extends Equatable {
  const SignInEvent();

  @override
  List<Object?> get props => <Object?>[];
}

/// Create an account with this name and number.
final class RegisterAsked extends SignInEvent {
  const RegisterAsked({required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  List<Object?> get props => <Object?>[name, phone];
}

/// Sign in with a number that was used before.
final class SignInAsked extends SignInEvent {
  const SignInAsked(this.phone);

  final String phone;

  @override
  List<Object?> get props => <Object?>[phone];
}

/// Register or sign in with a Google account.
final class GoogleAsked extends SignInEvent {
  const GoogleAsked();
}

final class CodeEntered extends SignInEvent {
  const CodeEntered(this.code);

  final String code;

  @override
  List<Object?> get props => <Object?>[code];
}

enum SignInStep { phone, codeSent, unknownNumber, done }

class SignInState extends Equatable {
  const SignInState({
    this.step = SignInStep.phone,
    this.account,
    this.busy = false,
    this.wrongCode = false,
    this.withGoogle = false,
    this.isNew = false,
    this.googleProblem,
    this.offline = false,
  });

  final SignInStep step;

  /// Who is signing in. Not trusted before [SignInStep.done].
  final Account? account;
  final bool busy;
  final bool wrongCode;

  final bool withGoogle;

  /// True after [SignInStep.done] when this account was made just now.
  final bool isNew;
  final GoogleProblem? googleProblem;

  /// The server did not answer, so nobody can sign in now.
  final bool offline;

  @override
  List<Object?> get props => <Object?>[
    step,
    account,
    busy,
    wrongCode,
    withGoogle,
    isNew,
    googleProblem,
    offline,
  ];
}

/// Registering and signing in share one flow: number, code, done. With Google
/// it is one step.
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc(this._repository, this._google, [this._sync]) : super(const SignInState()) {
    on<RegisterAsked>(_onRegisterAsked);
    on<SignInAsked>(_onSignInAsked);
    on<CodeEntered>(_onCodeEntered);
    on<GoogleAsked>(_onGoogleAsked);
  }

  final AccountRepository _repository;
  final GoogleAccounts _google;

  /// Null in tests that do not care about the internet.
  final SyncService? _sync;

  /// Emits the answer itself when there is no internet.
  Future<bool> _noInternet(Emitter<SignInState> emit, {bool withGoogle = false}) async {
    if (_sync == null || await _sync.checkOnline()) {
      return false;
    }
    emit(SignInState(offline: true, withGoogle: withGoogle));
    return true;
  }

  Future<void> _onRegisterAsked(RegisterAsked event, Emitter<SignInState> emit) async {
    emit(const SignInState(busy: true));
    if (_sync != null && await _noInternet(emit)) {
      return;
    }
    emit(
      SignInState(
        step: SignInStep.codeSent,
        account: Account(name: event.name.trim(), phone: event.phone.trim()),
      ),
    );
  }

  Future<void> _onSignInAsked(SignInAsked event, Emitter<SignInState> emit) async {
    final String phone = event.phone.trim();
    emit(const SignInState(busy: true));
    if (await _noInternet(emit)) {
      return;
    }
    final Account? known = await _repository.find(phone);
    emit(
      SignInState(
        step: known == null ? SignInStep.unknownNumber : SignInStep.codeSent,
        account: known ?? Account(name: '', phone: phone),
      ),
    );
  }

  Future<void> _onCodeEntered(CodeEntered event, Emitter<SignInState> emit) async {
    final Account? account = state.account;
    if (account == null || state.busy) {
      return;
    }
    emit(SignInState(step: SignInStep.codeSent, account: account, busy: true));
    if (await _repository.checkCode(account.phone, event.code)) {
      await _repository.save(account);
      emit(SignInState(step: SignInStep.done, account: account));
    } else {
      emit(SignInState(step: SignInStep.codeSent, account: account, wrongCode: true));
    }
  }

  Future<void> _onGoogleAsked(GoogleAsked event, Emitter<SignInState> emit) async {
    if (state.busy) {
      return;
    }
    emit(const SignInState(busy: true, withGoogle: true));
    if (await _noInternet(emit, withGoogle: true)) {
      return;
    }
    try {
      final GooglePerson? person = await _google.choose();
      if (person == null) {
        emit(const SignInState(withGoogle: true));
        return;
      }
      final Account? known = await _repository.findByEmail(person.email);
      final Account account = known ?? Account(name: person.name, email: person.email);
      await _repository.save(account);
      if (person.idToken case final String token) {
        // The pages do not wait. Without it the farms stay on the phone.
        unawaited(_sync?.connect(idToken: token, accessToken: person.accessToken));
      }
      emit(
        SignInState(
          step: SignInStep.done,
          account: account,
          withGoogle: true,
          isNew: known == null,
        ),
      );
    } on GoogleSignInFailure catch (e) {
      emit(SignInState(withGoogle: true, googleProblem: e.problem));
    }
  }
}
