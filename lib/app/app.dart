import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/app/app_router.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/home/presentation/cubit/jobs_cubit.dart';
import 'package:nff_farmer_app/features/money/presentation/cubit/last_season_cubit.dart';
import 'package:nff_farmer_app/features/photos/presentation/cubit/photos_cubit.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/features/sync/presentation/widgets/sync_keeper.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_keeper.dart';

/// Neat FarmerForce, the farmer app.
class FarmerApp extends StatelessWidget {
  const FarmerApp({super.key, this.firstPage = AppRoute.splash, this.firstArguments});

  final AppRoute firstPage;
  final Object? firstArguments;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    // Only state that more than one page reads lives up here.
    providers: <BlocProvider<Object?>>[
      BlocProvider<SettingsCubit>(create: (_) => locator<SettingsCubit>()..load()),
      BlocProvider<AccountCubit>(create: (_) => locator<AccountCubit>()..load(), lazy: false),
      BlocProvider<PlacesCubit>(create: (_) => locator<PlacesCubit>()..load()),
      BlocProvider<SignInBloc>(create: (_) => locator<SignInBloc>()),
      BlocProvider<FarmsCubit>(create: (_) => locator<FarmsCubit>()..start()),
      BlocProvider<DiaryCubit>(create: (_) => locator<DiaryCubit>()..start()),
      BlocProvider<JobsCubit>(create: (_) => locator<JobsCubit>()..start()),
      BlocProvider<PhotosCubit>(create: (_) => locator<PhotosCubit>()..start()),
      BlocProvider<SyncCubit>(create: (_) => locator<SyncCubit>()..start(), lazy: false),
      BlocProvider<WeatherCubit>(create: (_) => locator<WeatherCubit>()),
      BlocProvider<LastSeasonCubit>(create: (_) => locator<LastSeasonCubit>()..load()),
    ],
    child: BlocBuilder<SettingsCubit, AppSettings>(
      builder: (BuildContext context, AppSettings settings) => LanguageScope(
        language: settings.language,
        child: MaterialApp(
          title: 'NFF Farm',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(settings.look, tallLetters: settings.language == AppLanguage.khmer),
          onGenerateRoute: AppRouter.build,
          onGenerateInitialRoutes: (_) => <Route<Object?>>[
            AppRouter.build(RouteSettings(name: firstPage.name, arguments: firstArguments)),
          ],
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData media = MediaQuery.of(context);
            final double phoneScale = media.textScaler.scale(16) / 16;
            return MediaQuery(
              data: media.copyWith(
                // Big letters are welcome, but past 1.6 the pages break.
                textScaler: TextScaler.linear(
                  (phoneScale * settings.letterSize.scale).clamp(.85, 1.6),
                ),
              ),
              child: SyncKeeper(child: WeatherKeeper(child: child!)),
            );
          },
        ),
      ),
    ),
  );
}
