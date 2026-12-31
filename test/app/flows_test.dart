import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';

import '../support/test_app.dart';

void main() {
  setUpAll(loadAppFont);

  testWidgets('a new farmer registers and reaches the ready page', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.join, signedIn: false);
    await tester.tapText('Create an account');
    await tester.enterText(find.byType(TextFormField).at(0), 'Dara');
    await tester.enterText(find.byType(TextFormField).at(1), '98 765 432');

    await tester.tapText('Send me a code');
    expect(find.text('Tap the box first, if you agree.'), findsOneWidget);

    await tester.tapText('I agree to the rules and the privacy notice.');
    await tester.tapText('Send me a code');
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.settle();
    if (find.text('Enter the code').evaluate().isNotEmpty) {
      await tester.tapText('Go on');
    }
    expect(find.text('About you'), findsOneWidget);

    await tester.tapText('Do this later');
    expect(find.textContaining('Welcome, Dara'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('Google needs the agreement first, then registers', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.register, signedIn: false);
    await tester.tapText('Continue with Google');
    expect(find.text('Tap the box first, if you agree.'), findsOneWidget);

    await tester.tapText('I agree to the rules and the privacy notice.');
    await tester.tapText('Continue with Google');
    expect(find.text('About you'), findsOneWidget);
    await tester.tapText('Do this later');
    await tester.tapText('Later, show me the app');
    expect(find.text('Hello, Dara'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('one job less after a tap', (WidgetTester tester) async {
    await startApp(tester);
    expect(find.text('2 jobs left today'), findsOneWidget);
    await tester.tapText('Let water in');
    expect(find.text('1 job left today'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('a cost shows at once in the diary and in the money', (WidgetTester tester) async {
    await startApp(tester);
    await tester.tapText('Record work');
    await tester.tapText('Fertilizer');
    await tester.tapText('Road field, corn');
    await tester.tapText('Save');
    expect(find.text('It is in your farm diary.'), findsOneWidget);
    await tester.tapText('Done');

    await tester.tapText('Money');
    expect(find.text('1,015,000'), findsOneWidget);

    await tester.tapText('Farms');
    await tester.tapText('Road field');
    expect(find.text('Fertilizer, 1 bag'), findsWidgets);
    expect(find.text('6 January'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('a new farm goes from land to crop to the list', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.land);
    await tester.tapText('Sandy soil');
    await tester.tapText('Cassava');
    await tester.tapText('Grow cassava here');
    await tester.tapText('Add this farm');
    await tester.tapText('Farms');
    expect(find.text('Cassava farm'), findsWidgets);
    await tester.stopApp();
  });

  testWidgets('drawing a border measures the land', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.drawBorder);
    final Offset middle = tester.getCenter(find.byType(FarmMap));
    for (final Offset step in const <Offset>[
      Offset(-100, -100),
      Offset(100, -100),
      Offset(100, 100),
      Offset(-100, 100),
    ]) {
      await tester.tapAt(middle + step);
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('4 corners'), findsOneWidget);
    // 200 by 200 on the screen is about 83 m by 82 m on the land at zoom 18.5.
    expect(find.textContaining('0.68', findRichText: true), findsOneWidget);
    await tester.tapText('Undo');
    expect(find.text('3 corners'), findsOneWidget);
    await tester.tapText('Close the border');
    expect(find.text('Save this border'), findsOneWidget);
    await tester.stopApp();
  });

  testWidgets('language and theme change the whole app', (WidgetTester tester) async {
    await startApp(tester, at: AppRoute.settings);
    await tester.tapText('Language');
    await tester.tapText('ខ្មែរ');
    await tester.tapText('រួចរាល់');
    expect(find.text('ការកំណត់'), findsOneWidget);

    await tester.tapText('រូបរាង');
    await tester.tapText('ងងឹត');
    final BuildContext context = tester.element(find.text('រូបរាង').first);
    expect(Theme.of(context).brightness, Brightness.dark);
    await tester.stopApp();
  });
}
