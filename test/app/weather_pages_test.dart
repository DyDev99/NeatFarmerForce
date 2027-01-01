import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/app/app_shell.dart';
import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/sync/data/mock_sync_service.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/hint_card.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/month_grid.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/work_rows.dart';
import 'package:nff_farmer_app/shared/shared.dart';

import '../support/test_app.dart';
import '../support/weather.dart';

/// Heavy rain and wind in the afternoon, and holes in the numbers.
WeatherReport _stormy({DateTime? loadedAt}) => weather(
  loadedAt: loadedAt,
  weeks: <DateTime, RainOutlook>{
    DateTime(2027, 1, 18): RainOutlook.wetter,
    DateTime(2027, 1, 25): RainOutlook.drier,
  },
  change: (HourForecast h) => h.at.hour >= 14 && h.at.hour < 18
      ? hour(h.at, rainChance: 90, rainMm: 18, windKmh: 45, gustKmh: 70, feelsLike: 42, code: 95)
      : h.at.day == 9
      ? HourForecast(at: h.at)
      : h,
);

class _Refuses implements PhoneLocation {
  @override
  Stream<LocationFix> watch() => Stream<LocationFix>.error(LocationProblem.notAllowed);
}

const MapPoint _village = MapPoint(11, 105);

void main() {
  setUpAll(loadAppFont);

  Finder text(String t) => find.text(t, skipOffstage: false);
  Finder has(String t) => find.textContaining(t, skipOffstage: false);

  Future<FakeWeather> open(
    WidgetTester tester,
    FakeWeather service, {
    AppRoute at = AppRoute.home,
    Object? arguments = AppTab.weather,
    AppSettings settings = const AppSettings(),
    Size size = const Size(390, 844),
    bool online = true,
    bool settle = true,
  }) async {
    await startApp(
      tester,
      at: at,
      arguments: arguments,
      settings: settings,
      size: size,
      settle: settle,
      weather: service,
      sync: MockSyncService(SyncState(online: online)),
    );
    return service;
  }

  group('the weather tab', () {
    testWidgets('ready: now stands on top, then the farms, then the advice', (
      WidgetTester tester,
    ) async {
      await open(tester, FakeWeather(answer: weather()));
      double top(String t) => tester.getTopLeft(text(t)).dy;
      expect(top('Now'), lessThan(top('Canal field')));
      expect(top('Canal field'), lessThan(top('Can I work today?')));
      expect(top('Can I work today?'), lessThan(top('Next 24 hours')));
      expect(top('Next 24 hours'), lessThan(top('Next 7 days')));
      expect(top('Next 7 days'), lessThan(top('More numbers')));
      // The calendar stands in the row of the title, on the right.
      final Rect title = tester.getRect(text('Weather').first);
      final Rect month = tester.getRect(find.widgetWithText(PillButton, '30 days'));
      expect(month.left, greaterThan(title.right));
      expect(month.top, lessThan(title.bottom));
      expect(find.byType(FitBadge, skipOffstage: false), findsNWidgets(4));
      expect(find.byType(HintCard, skipOffstage: false), findsNothing);
      expect(text('Follow the product label first.'), findsOneWidget);
      expect(has('Weather data by Open-Meteo.com'), findsOneWidget);
      expect(has('Updated today 6:30'), findsOneWidget);
      await tester.stopApp();
    });

    testWidgets('a warning stands above the advice, with the free calls', (
      WidgetTester tester,
    ) async {
      await open(tester, FakeWeather(answer: _stormy()));
      expect(
        tester.getTopLeft(find.byType(HintCard)).dy,
        lessThan(tester.getTopLeft(text('Can I work today?')).dy),
      );
      expect(text('A hint from the forecast, not an official warning.'), findsOneWidget);
      expect(text('Free flood and storm calls: 1294'), findsOneWidget);
      expect(text('Call 1294'), findsOneWidget);
      await tester.stopApp();
    });

    testWidgets('loading shows no advice', (WidgetTester tester) async {
      await open(tester, FakeWeather(answer: weather())..hangs = true, settle: false);
      expect(find.byType(AppSkeleton), findsOneWidget);
      expect(find.byType(WorkRows), findsNothing);
      await tester.stopApp();
      await tester.pump(const Duration(days: 2));
    });

    testWidgets('no internet and nothing saved: an error to try again', (
      WidgetTester tester,
    ) async {
      final FakeWeather service = await open(tester, FakeWeather(), online: false);
      expect(find.byType(AppErrorState), findsOneWidget);
      service.answer = weather();
      await tester.tapText('Try again');
      expect(find.byType(AppErrorState), findsNothing);
      expect(text('Can I work today?'), findsOneWidget);
      await tester.stopApp();
    });

    testWidgets('no internet, weather of this morning: still good to use', (
      WidgetTester tester,
    ) async {
      final WeatherReport saved = weather(loadedAt: weatherNow.subtract(const Duration(hours: 5)));
      await open(tester, FakeWeather(kept: saved), online: false);
      expect(has('Updated today 1:30'), findsOneWidget);
      expect(text('Good'), findsWidgets);
      expect(has('Old forecast'), findsNothing);
      await tester.stopApp();
    });

    testWidgets('no internet, old weather: no advice at all', (WidgetTester tester) async {
      final FakeWeather service = await open(
        tester,
        FakeWeather(kept: _stormy(loadedAt: weatherNow.subtract(const Duration(hours: 25)))),
        online: false,
      );
      expect(text('No internet. Old forecast'), findsOneWidget);
      expect(text('We do not know'), findsNWidgets(4));
      for (final String t in <String>['Good', 'Be careful', 'Wait', 'Now', 'Next 24 hours']) {
        expect(text(t), findsNothing, reason: t);
      }
      expect(find.byType(HintCard, skipOffstage: false), findsNothing);
      service.answer = weather();
      await tester.tapText('Try again');
      expect(has('Old forecast'), findsNothing);
      expect(text('Good'), findsWidgets);
      await tester.stopApp();
    });

    testWidgets('each farm has its own weather', (WidgetTester tester) async {
      final FakeWeather service = await open(tester, FakeWeather(answer: weather()));
      // Two of the three farms lie side by side and share one question.
      expect(service.asked, 2);
      await tester.tapText('Road field');
      expect(find.textContaining(RegExp(r'^Road field\. .*Updated today')), findsOneWidget);
      await tester.stopApp();
    });

    testWidgets('more numbers are closed until the farmer opens them', (WidgetTester tester) async {
      await open(tester, FakeWeather(answer: weather()));
      expect(text('Strongest gusts today'), findsNothing);
      await tester.ensureVisible(text('More numbers'));
      await tester.pumpAndSettle();
      await tester.tapText('More numbers');
      expect(text('Strongest gusts today'), findsWidgets);
      await tester.stopApp();
    });
  });

  group('no place', () {
    /// A farm without a border or a place, and a farmer without an address.
    Future<void> bare(WidgetTester tester) async {
      await open(tester, FakeWeather(answer: weather()));
      await tester.keepOnly(
        const Farm(id: 'new', name: 'New field', crop: Crop.corn, land: LandKind.red, hectares: 1),
      );
    }

    testWidgets('a farm without a place shows the village, and asks', (WidgetTester tester) async {
      await bare(tester);
      expect(text('Can I work today?'), findsOneWidget);
      expect(text('Where is this farm?'), findsOneWidget);
      await tester.ensureVisible(text('Set the place'));
      await tester.pumpAndSettle();
      await tester.tapText('Set the place');
      locator
        ..unregister<PhoneLocation>()
        ..registerSingleton<PhoneLocation>(_Refuses());
      await tester.tapText('Use where I am now');
      expect(text(LocationProblem.notAllowed.message), findsOneWidget);
      expect(text('Or choose the place'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.stopApp();
    });
  });

  group('the month', () {
    testWidgets('a tap on a far day tells only the pattern', (WidgetTester tester) async {
      await open(
        tester,
        FakeWeather(answer: _stormy()),
        at: AppRoute.weatherMonth,
        arguments: 'canal',
      );
      expect(find.byType(MonthGrid), findsOneWidget);
      expect(text('Days far away can change. Check again each morning.'), findsOneWidget);
      expect(text('See this day'), findsOneWidget);
      // 25 January is day 20.
      await tester.ensureVisible(text('25').first);
      await tester.pumpAndSettle();
      await tester.tapText('25');
      expect(text('This day is too far away to know more.'), findsOneWidget);
      expect(text('See this day'), findsNothing);
      expect(has(' mm'), findsNothing);
      await tester.stopApp();
    });

    testWidgets('a near day opens its own page', (WidgetTester tester) async {
      await open(
        tester,
        FakeWeather(answer: _stormy()),
        at: AppRoute.weatherMonth,
        arguments: 'canal',
      );
      await tester.tapText('8');
      await tester.ensureVisible(text('See this day'));
      await tester.pumpAndSettle();
      await tester.tapText('See this day');
      expect(text('What fits on this day'), findsOneWidget);
      expect(text('Most likely from 14:00 to 18:00'), findsOneWidget);
      await tester.stopApp();
    });
  });

  final List<(String, AppRoute, Object?)> pages = <(String, AppRoute, Object?)>[
    ('tab', AppRoute.home, AppTab.weather),
    ('month', AppRoute.weatherMonth, 'canal'),
    ('day', AppRoute.weatherDay, (farmId: 'canal', day: DateTime(2027, 1, 7))),
    ('a day that may change', AppRoute.weatherDay, (farmId: 'canal', day: DateTime(2027, 1, 15))),
    ('a day without numbers', AppRoute.weatherDay, (farmId: 'canal', day: DateTime(2027, 1, 9))),
    ('place', AppRoute.weatherPlace, 'canal'),
  ];
  for (final (String name, AppRoute route, Object? arguments) in pages) {
    for (final AppLook look in AppLook.values) {
      for (final AppLanguage language in AppLanguage.values) {
        testWidgets('$name fits 320 wide with large letters, ${look.name}, ${language.name}', (
          WidgetTester tester,
        ) async {
          final AppSettings settings = AppSettings(
            look: look,
            letterSize: LetterSize.large,
            language: language,
          );
          for (final bool old in <bool>[false, true]) {
            final WeatherReport r = _stormy(
              loadedAt: old ? weatherNow.subtract(const Duration(hours: 30)) : null,
            );
            await open(
              tester,
              old ? FakeWeather(kept: r, chosen: _village) : FakeWeather(answer: r),
              at: route,
              arguments: arguments,
              settings: settings,
              size: const Size(320, 640),
              online: !old,
            );
            expect(tester.takeException(), isNull);
            if (route == AppRoute.home && !old) {
              final Finder more = text(translate(language, 'More numbers'));
              await tester.ensureVisible(more);
              await tester.pumpAndSettle();
              await tester.tap(more);
              await tester.settle();
              expect(tester.takeException(), isNull);
            }
            await tester.stopApp();
          }
        });
      }
    }
  }
}
