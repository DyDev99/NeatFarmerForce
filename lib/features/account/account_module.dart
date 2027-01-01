import 'package:get_it/get_it.dart';

import 'package:nff_farmer_app/core/database/app_database.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/features/account/data/local_account_repository.dart';
import 'package:nff_farmer_app/features/account/data/mock_account_repository.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';

class AccountModule implements FeatureModule {
  const AccountModule();

  @override
  void register(GetIt locator, DataMode mode) {
    locator
      ..registerLazySingleton<AccountRepository>(
        () => switch (mode) {
          DataMode.mock => MockAccountRepository(),
          DataMode.local => LocalAccountRepository(locator<AppDatabase>()),
        },
      )
      ..registerFactory<AccountCubit>(() => AccountCubit(locator(), locator(), locator()))
      ..registerFactory<SignInBloc>(() => SignInBloc(locator(), locator(), locator()));
  }
}
