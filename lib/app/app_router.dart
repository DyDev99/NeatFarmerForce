import 'package:nff_farmer_app/app/app_shell.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/about_you_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/account_ready_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/choose_language_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/code_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/edit_profile_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/join_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/onboarding_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/people_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/profile_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/register_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/sign_in_page.dart';
import 'package:nff_farmer_app/features/account/presentation/pages/splash_page.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/all_farms_map_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/border_way_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/check_leaf_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/crops_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/draw_border_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/farm_map_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/farm_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/land_match_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/land_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/name_farm_page.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/walk_border_page.dart';
import 'package:nff_farmer_app/features/money/presentation/pages/analysis_page.dart';
import 'package:nff_farmer_app/features/money/presentation/pages/compare_page.dart';
import 'package:nff_farmer_app/features/money/presentation/pages/costs_page.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/pages/record_details_page.dart';
import 'package:nff_farmer_app/features/records/presentation/pages/record_page.dart';
import 'package:nff_farmer_app/features/records/presentation/pages/saved_page.dart';
import 'package:nff_farmer_app/features/records/presentation/pages/speak_page.dart';
import 'package:nff_farmer_app/features/settings/presentation/pages/language_page.dart';
import 'package:nff_farmer_app/features/settings/presentation/pages/reminders_page.dart';
import 'package:nff_farmer_app/features/settings/presentation/pages/settings_page.dart';
import 'package:nff_farmer_app/features/settings/presentation/pages/theme_page.dart';
import 'package:nff_farmer_app/features/showcase/presentation/pages/showcase_page.dart';
import 'package:nff_farmer_app/features/showcase/presentation/showcase_category.dart';
import 'package:nff_farmer_app/features/weather/presentation/pages/weather_day_page.dart';
import 'package:nff_farmer_app/features/weather/presentation/pages/weather_month_page.dart';
import 'package:nff_farmer_app/features/weather/presentation/pages/weather_place_page.dart';

/// Turns an [AppRoute] into a page. The only file that knows every page.
abstract final class AppRouter {
  static Route<Object?> build(RouteSettings settings) {
    final AppRoute route = AppRoute.values.asNameMap()[settings.name] ?? AppRoute.home;
    return MaterialPageRoute<Object?>(
      settings: settings,
      builder: (_) => _page(route, settings.arguments),
    );
  }

  static Widget _page(AppRoute route, Object? arguments) => switch (route) {
    AppRoute.splash => const SplashPage(),
    AppRoute.chooseLanguage => const ChooseLanguagePage(),
    AppRoute.onboarding => const OnboardingPage(),
    AppRoute.join => const JoinPage(),
    AppRoute.register => const RegisterPage(),
    AppRoute.registerCode => const CodePage(isNewAccount: true),
    AppRoute.aboutYou => const AboutYouPage(),
    AppRoute.accountReady => const AccountReadyPage(),
    AppRoute.signIn || AppRoute.unknownNumber => const SignInPage(),
    AppRoute.signInCode => const CodePage(isNewAccount: false),
    AppRoute.home => AppShell(firstTab: arguments is AppTab ? arguments : AppTab.today),
    AppRoute.record => RecordPage(farmId: arguments as String?),
    AppRoute.recordDetails => switch (arguments) {
      (kind: final WorkKind kind, farmId: final String? farmId) => RecordDetailsPage(
        kind: kind,
        farmId: farmId,
      ),
      _ => const RecordDetailsPage(kind: WorkKind.feed),
    },
    AppRoute.speak => const SpeakPage(),
    AppRoute.saved => const SavedPage(),
    AppRoute.farm => FarmPage(farmId: arguments! as String),
    AppRoute.allFarmsMap => const AllFarmsMapPage(),
    AppRoute.farmMap => FarmMapPage(farmId: arguments! as String),
    AppRoute.borderWay => BorderWayPage(farmId: arguments as String?),
    AppRoute.drawBorder => DrawBorderPage(farmId: arguments as String?),
    AppRoute.walkBorder => WalkBorderPage(farmId: arguments as String?),
    AppRoute.checkLeaf => const CheckLeafPage(),
    AppRoute.crops => const CropsPage(),
    AppRoute.land => const LandPage(),
    AppRoute.landMatch => LandMatchPage(land: arguments is LandKind ? arguments : LandKind.river),
    AppRoute.nameFarm => switch (arguments) {
      (crop: final Crop crop, land: final LandKind land) => NameFarmPage(crop: crop, land: land),
      _ => const NameFarmPage(crop: Crop.banana, land: LandKind.river),
    },
    AppRoute.weatherMonth => WeatherMonthPage(farmId: arguments as String?),
    AppRoute.weatherDay => switch (arguments) {
      (farmId: final String? farmId, day: final DateTime day) => WeatherDayPage(
        farmId: farmId,
        day: day,
      ),
      _ => WeatherDayPage(farmId: null, day: AppClock.cambodia().dayOnly),
    },
    AppRoute.weatherPlace => WeatherPlacePage(farmId: arguments as String?),
    AppRoute.analysis => const AnalysisPage(),
    AppRoute.costs => const CostsPage(),
    AppRoute.compare => const ComparePage(),
    AppRoute.profile => const ProfilePage(),
    AppRoute.editProfile => const EditProfilePage(),
    AppRoute.people => const PeoplePage(),
    AppRoute.reminders => const RemindersPage(),
    AppRoute.settings => const SettingsPage(),
    AppRoute.theme => const ThemePage(),
    AppRoute.language => const LanguagePage(),
    AppRoute.uiKit => ShowcasePage(
      initial: arguments is ShowcaseCategory ? arguments : ShowcaseCategory.foundations,
    ),
  };
}
