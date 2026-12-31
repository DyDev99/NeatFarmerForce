import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';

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

  @override
  List<Object?> get props => <Object?>[
    step,
    account,
    busy,
    wrongCode,
    withGoogle,
    isNew,
    googleProblem,
  ];
}

/// Registering and signing in share one flow: number, code, done. With Google
/// it is one step.
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc(this._repository, this._google) : super(const SignInState()) {
    on<RegisterAsked>(
      (RegisterAsked e, Emitter<SignInState> emit) => emit(
        SignInState(
          step: SignInStep.codeSent,
          account: Account(name: e.name.trim(), phone: e.phone.trim()),
        ),
      ),
    );
    on<SignInAsked>(_onSignInAsked);
    on<CodeEntered>(_onCodeEntered);
    on<GoogleAsked>(_onGoogleAsked);
  }

  final AccountRepository _repository;
  final GoogleAccounts _google;

  Future<void> _onSignInAsked(SignInAsked event, Emitter<SignInState> emit) async {
    final String phone = event.phone.trim();
    emit(const SignInState(busy: true));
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
    try {
      final GooglePerson? person = await _google.choose();
      if (person == null) {
        emit(const SignInState(withGoogle: true));
        return;
      }
      final Account? known = await _repository.findByEmail(person.email);
      final Account account = known ?? Account(name: person.name, email: person.email);
      await _repository.save(account);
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
