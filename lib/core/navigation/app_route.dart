import 'package:nff_farmer_app/core/flutter_ui.dart';

/// Every page of the app. Features open pages by name, so no feature needs to
/// import the pages of another one. `lib/app/app_router.dart` builds them.
enum AppRoute {
  // Start
  splash,
  chooseLanguage,
  onboarding,
  join,
  register,
  registerCode,
  aboutYou,
  accountReady,
  signIn,
  signInCode,
  unknownNumber,
  // Main tabs
  home,
  // Record work
  record,
  recordDetails,
  speak,
  saved,
  // Farms
  farm,
  allFarmsMap,
  farmMap,
  borderWay,
  drawBorder,
  walkBorder,
  checkLeaf,
  crops,
  land,
  landMatch,
  nameFarm,
  // Weather
  weatherMonth,
  weatherDay,
  weatherPlace,
  // Money
  analysis,
  costs,
  compare,
  // Profile and settings
  profile,
  editProfile,
  people,
  reminders,
  settings,
  theme,
  language,
  uiKit,
}

extension AppNavigation on BuildContext {
  /// Opens a page on top. The result is what the page popped with.
  Future<Object?> open(AppRoute route, {Object? arguments}) =>
      Navigator.of(this).pushNamed<Object?>(route.name, arguments: arguments);

  /// Opens a page in place of this one.
  Future<Object?> openInstead(AppRoute route, {Object? arguments}) =>
      Navigator.of(this).pushReplacementNamed<Object?, Object?>(route.name, arguments: arguments);

  /// Opens a page and forgets all pages before it.
  Future<Object?> openFresh(AppRoute route, {Object? arguments}) =>
      Navigator.of(this)
          .pushNamedAndRemoveUntil<Object?>(route.name, (_) => false, arguments: arguments);

  /// Back to the main tabs.
  void backToHome() =>
      Navigator.of(this)
          .popUntil((Route<Object?> r) => r.settings.name == AppRoute.home.name || r.isFirst);

  void back([Object? result]) => Navigator.of(this).pop(result);
}
