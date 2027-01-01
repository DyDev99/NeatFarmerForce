import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/features/account/data/mock_account_repository.dart';
import 'package:nff_farmer_app/features/account/data/mock_google_accounts.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/sync/data/mock_sync_service.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

void main() {
  late MockAccountRepository repository;
  late GoogleAccounts google;
  const GoogleAccounts google_ = MockGoogleAccounts(latency: Duration.zero);
  setUp(() {
    repository = MockAccountRepository(latency: Duration.zero);
    google = const MockGoogleAccounts(latency: Duration.zero);
  });

  const Account dara = Account(name: 'Dara', phone: '98 765 432');

  blocTest<SignInBloc, SignInState>(
    'a new farmer registers with a name, a number and a code',
    build: () => SignInBloc(repository, google),
    act: (SignInBloc b) => b
      ..add(const RegisterAsked(name: ' Dara ', phone: '98 765 432'))
      ..add(const CodeEntered('123456')),
    wait: const Duration(milliseconds: 20),
    expect: () => const <SignInState>[
      SignInState(busy: true),
      SignInState(step: SignInStep.codeSent, account: dara),
      SignInState(step: SignInStep.codeSent, account: dara, busy: true),
      SignInState(step: SignInStep.done, account: dara),
    ],
    verify: (_) async => expect(await repository.current(), dara),
  );

  blocTest<SignInBloc, SignInState>(
    'a wrong code keeps the farmer on the code page',
    build: () => SignInBloc(repository, google),
    act: (SignInBloc b) => b
      ..add(const RegisterAsked(name: 'Dara', phone: '98 765 432'))
      ..add(const CodeEntered('12')),
    wait: const Duration(milliseconds: 20),
    skip: 3,
    expect: () => const <SignInState>[
      SignInState(step: SignInStep.codeSent, account: dara, wrongCode: true),
    ],
    verify: (_) async => expect(await repository.current(), isNull),
  );

  for (final (String name, SignInEvent event, bool google) in <(String, SignInEvent, bool)>[
    ('registering', const RegisterAsked(name: 'Dara', phone: '98 765 432'), false),
    ('a phone number', const SignInAsked('12 345 678'), false),
    ('Google', const GoogleAsked(), true),
  ]) {
    blocTest<SignInBloc, SignInState>(
      'without internet $name says so and does not go on',
      build: () => SignInBloc(repository, google_, MockSyncService(const SyncState(online: false))),
      act: (SignInBloc b) => b.add(event),
      wait: const Duration(milliseconds: 20),
      expect: () => <SignInState>[
        SignInState(busy: true, withGoogle: google),
        SignInState(offline: true, withGoogle: google),
      ],
      verify: (_) async => expect(await repository.current(), isNull),
    );
  }

  blocTest<SignInBloc, SignInState>(
    'an unknown number is told so',
    build: () => SignInBloc(repository, google),
    act: (SignInBloc b) => b.add(const SignInAsked('11 111 111')),
    wait: const Duration(milliseconds: 20),
    skip: 1,
    expect: () => const <SignInState>[
      SignInState(
        step: SignInStep.unknownNumber,
        account: Account(name: '', phone: '11 111 111'),
      ),
    ],
  );

  blocTest<SignInBloc, SignInState>(
    'spaces in a known number do not matter',
    build: () => SignInBloc(repository, google),
    act: (SignInBloc b) => b.add(const SignInAsked('12345678')),
    wait: const Duration(milliseconds: 20),
    skip: 1,
    verify: (SignInBloc b) => expect(b.state.account?.name, 'Sok'),
  );

  const Account googleDara = Account(name: 'Dara', email: 'dara@example.com');

  blocTest<SignInBloc, SignInState>(
    'a new person registers with Google in one step',
    build: () => SignInBloc(repository, google),
    act: (SignInBloc b) => b.add(const GoogleAsked()),
    wait: const Duration(milliseconds: 20),
    expect: () => const <SignInState>[
      SignInState(busy: true, withGoogle: true),
      SignInState(step: SignInStep.done, account: googleDara, withGoogle: true, isNew: true),
    ],
    verify: (_) async => expect(await repository.current(), googleDara),
  );

  blocTest<SignInBloc, SignInState>(
    'a known Google account signs in and keeps its details',
    setUp: () => repository.save(googleDara.copyWith(placeCode: '21')),
    build: () => SignInBloc(repository, google),
    act: (SignInBloc b) => b.add(const GoogleAsked()),
    wait: const Duration(milliseconds: 20),
    verify: (SignInBloc b) {
      expect(b.state.isNew, isFalse);
      expect(b.state.account?.placeCode, '21');
    },
  );

  blocTest<SignInBloc, SignInState>(
    'closing the Google window changes nothing',
    build: () =>
        SignInBloc(repository, const MockGoogleAccounts(person: null, latency: Duration.zero)),
    act: (SignInBloc b) => b.add(const GoogleAsked()),
    wait: const Duration(milliseconds: 20),
    skip: 1,
    expect: () => const <SignInState>[SignInState(withGoogle: true)],
    verify: (_) async => expect(await repository.current(), isNull),
  );

  blocTest<SignInBloc, SignInState>(
    'a problem with Google is told to the farmer',
    build: () => SignInBloc(
      repository,
      const MockGoogleAccounts(problem: GoogleProblem.notSetUp, latency: Duration.zero),
    ),
    act: (SignInBloc b) => b.add(const GoogleAsked()),
    wait: const Duration(milliseconds: 20),
    skip: 1,
    expect: () => const <SignInState>[
      SignInState(withGoogle: true, googleProblem: GoogleProblem.notSetUp),
    ],
  );
}
