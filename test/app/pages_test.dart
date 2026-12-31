import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';

import 'package:nff_farmer_app/features/showcase/presentation/showcase_category.dart';

import '../support/test_app.dart';

/// Pages that need an argument. All others open without one.
const Map<AppRoute, Object> _arguments = <AppRoute, Object>{
  AppRoute.farm: 'canal',
  AppRoute.farmMap: 'canal',
  AppRoute.borderWay: 'canal',
  AppRoute.drawBorder: 'canal',
  AppRoute.walkBorder: 'canal',
  AppRoute.recordDetails: (kind: WorkKind.harvest, farmId: 'road'),
  AppRoute.nameFarm: (crop: Crop.rice, land: LandKind.low),
};

/// Opens every page of the app. A page that breaks or runs off the screen
/// fails its test.
void main() {
  setUpAll(loadAppFont);

  for (final ShowcaseCategory chapter in ShowcaseCategory.values) {
    testWidgets('UI kit: ${chapter.name}', (WidgetTester tester) async {
      await startApp(tester, at: AppRoute.uiKit, arguments: chapter, settle: false);
      await tester.stopApp();
    });
  }

  for (final AppRoute route in AppRoute.values) {
    testWidgets('${route.name} opens on a phone', (WidgetTester tester) async {
      await startApp(tester, at: route, arguments: _arguments[route]);
      await tester.stopApp();
    });

    testWidgets('${route.name} opens in Khmer, dark, large, on a small phone', (
      WidgetTester tester,
    ) async {
      await startApp(
        tester,
        at: route,
        arguments: _arguments[route],
        size: const Size(320, 640),
        settings: const AppSettings(
          look: AppLook.dark,
          letterSize: LetterSize.large,
          language: AppLanguage.khmer,
        ),
      );
      await tester.stopApp();
    });
  }
}
