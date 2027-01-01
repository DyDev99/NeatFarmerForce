import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/localization/strings_km.dart';
import 'package:nff_farmer_app/features/photos/domain/photos_repository.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/shared/shared.dart';

import '../support/test_app.dart';

final Uint8List _picture = img.encodeJpg(img.Image(width: 8, height: 8));

class _Camera implements PhotoCamera {
  bool broken = false;
  bool closed = false;
  final List<String> asked = <String>[];

  Uint8List? _give(String what) {
    asked.add(what);
    if (broken) {
      throw StateError('not allowed');
    }
    return closed ? null : _picture;
  }

  @override
  Future<Uint8List?> take({bool self = false}) async => _give(self ? 'self' : 'work');

  @override
  Future<Uint8List?> choose() async => _give('choose');
}

/// Keeps the photo of the farmer in a real file.
class _Photos implements PhotosRepository {
  _Photos(this.folder);

  final Directory folder;
  final StreamController<List<WorkPhoto>> _changes = StreamController<List<WorkPhoto>>.broadcast();
  int _next = 0;

  @override
  Stream<List<WorkPhoto>> watchAll() => _changes.stream;

  @override
  Future<void> add({
    required String farmId,
    required String recordId,
    required Uint8List photo,
  }) async {}

  @override
  Future<void> setProfile(Uint8List? photo) async {
    final String path = '${folder.path}/${_next++}.jpg';
    if (photo != null) {
      File(path).writeAsBytesSync(photo);
    }
    _changes.add(<WorkPhoto>[
      if (photo != null) WorkPhoto(id: path, farmId: '', recordId: profilePhoto, path: path),
    ]);
  }
}

void main() {
  setUpAll(loadAppFont);

  late Directory folder;
  late _Camera camera;
  setUp(() {
    folder = Directory.systemTemp.createTempSync('nff-face');
    camera = _Camera();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> start(WidgetTester tester, AppRoute at, {AppLanguage? language}) => startApp(
    tester,
    at: at,
    size: language == null ? const Size(390, 844) : const Size(320, 640),
    settings: language == null
        ? const AppSettings()
        : AppSettings(language: language, letterSize: LetterSize.large),
    prepare: () {
      locator
        ..unregister<PhotoCamera>()
        ..unregister<PhotosRepository>()
        ..registerSingleton<PhotoCamera>(camera)
        ..registerSingleton<PhotosRepository>(_Photos(folder));
    },
  );

  Finder withPhoto() =>
      find.byWidgetPredicate((Widget w) => w is AppAvatar && w.image != null, skipOffstage: false);

  testWidgets('a photo is taken, chosen and removed in the details', (WidgetTester tester) async {
    await start(tester, AppRoute.editProfile);
    expect(withPhoto(), findsNothing);
    await tester.tapText('Change photo');
    expect(find.text('Remove this photo'), findsNothing);
    await tester.tapText('Take a photo');
    expect(camera.asked, <String>['self']);
    expect(withPhoto(), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.byType(AppAvatar));
    await tester.settle();
    await tester.tapText('Choose from your photos');
    expect(camera.asked.last, 'choose');
    expect(withPhoto(), findsOneWidget);

    await tester.tapText('Change photo');
    await tester.tapText('Remove this photo');
    expect(withPhoto(), findsNothing);
    await tester.stopApp();
  });

  testWidgets('a closed camera says nothing, and a broken one says what to do', (
    WidgetTester tester,
  ) async {
    await start(tester, AppRoute.editProfile);
    camera.closed = true;
    await tester.tapText('Change photo');
    await tester.tapText('Take a photo');
    expect(find.byType(SnackBar), findsNothing);

    camera.broken = true;
    await tester.tapText('Change photo');
    await tester.tapText('Take a photo');
    expect(find.textContaining('The camera did not open'), findsOneWidget);
    await tester.tapText('Change photo');
    await tester.tapText('Choose from your photos');
    expect(find.textContaining('This photo did not work'), findsOneWidget);
    await tester.stopApp();
  });

  for (final AppRoute route in const <AppRoute>[AppRoute.profile, AppRoute.home]) {
    testWidgets('${route.name} shows the photo', (WidgetTester tester) async {
      await start(tester, route);
      await locator<PhotosRepository>().setProfile(_picture);
      await tester.settle();
      expect(withPhoto(), findsOneWidget);
      await tester.stopApp();
    });
  }

  testWidgets('a new farmer adds a photo in Khmer on a small phone', (WidgetTester tester) async {
    await start(tester, AppRoute.aboutYou, language: AppLanguage.khmer);
    await tester.tapText(stringsKm['Add your photo']!);
    await tester.tapText(stringsKm['Take a photo']!);
    expect(camera.asked, <String>['self']);
    expect(find.text(stringsKm['Change photo']!), findsOneWidget);
    await tester.stopApp();
  });
}
