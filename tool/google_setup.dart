// Checks the Firebase files, or puts new ones in the right place.
//
//   dart run tool/google_setup.dart
//   dart run tool/google_setup.dart google-services.json GoogleService-Info.plist
//
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

const String appId = 'com.neatfarmerforce.nff';
const String androidFile = 'android/app/google-services.json';
const String iosFile = 'ios/Runner/GoogleService-Info.plist';
const String linkFile = 'ios/Flutter/Google.xcconfig';

void main(List<String> arguments) {
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('Run this from the project folder, where pubspec.yaml is.');
    exitCode = 2;
    return;
  }
  for (final String path in arguments) {
    final File file = File(path);
    if (!file.existsSync()) {
      stderr.writeln('File not found: $path');
      exitCode = 2;
      return;
    }
    final bool isAndroid = path.endsWith('.json');
    if (!isAndroid && !path.endsWith('.plist')) {
      stderr.writeln('Give a .json and a .plist file. This is neither: $path');
      exitCode = 2;
      return;
    }
    final String target = isAndroid ? androidFile : iosFile;
    if (file.absolute.path != File(target).absolute.path) {
      file.copySync(target);
      print('Copied $path to $target');
    }
  }
  for (final String path in <String>[androidFile, iosFile]) {
    if (!File(path).existsSync()) {
      stderr.writeln(
        '$path is missing. It is private, so it is not in git. See docs/GOOGLE_SIGN_IN.md.',
      );
      exitCode = 1;
      return;
    }
  }
  final bool android = _checkAndroid();
  final bool ios = _checkIos();
  print(
    android && ios
        ? '\nGoogle sign in is ready on both. Run the app on a real phone to try it.'
        : '\nNot ready yet. See docs/GOOGLE_SIGN_IN.md.',
  );
  exitCode = android && ios ? 0 : 1;
}

void _line(String what, {required bool ok, required String fix}) =>
    print(ok ? '  ok       $what' : '  MISSING  $what\n           $fix');

bool _checkAndroid() {
  print('\nAndroid: $androidFile');
  final Map<String, Object?> json =
      jsonDecode(File(androidFile).readAsStringSync()) as Map<String, Object?>;
  Map<String, Object?>? client;
  for (final Object? c in json['client'] as List<Object?>? ?? <Object?>[]) {
    final Map<String, Object?> info =
        (c! as Map<String, Object?>)['client_info']! as Map<String, Object?>;
    final Map<String, Object?>? app = info['android_client_info'] as Map<String, Object?>?;
    if (app?['package_name'] == appId) {
      client = c as Map<String, Object?>;
    }
  }
  final Set<Object?> kinds = <Object?>{
    for (final Object? o in client?['oauth_client'] as List<Object?>? ?? <Object?>[])
      (o! as Map<String, Object?>)['client_type'],
  };
  _line('app $appId', ok: client != null, fix: 'This file is for another app.');
  _line(
    'web client id',
    ok: kinds.contains(3),
    fix: 'Turn on Google in Firebase > Authentication > Sign-in method, then download again.',
  );
  _line(
    'Android client id',
    ok: kinds.contains(1),
    fix: 'Add your SHA-1 in Firebase > Project settings > Your apps, then download again.',
  );
  return client != null && kinds.containsAll(<Object?>[1, 3]);
}

String? _value(String plist, String key) =>
    RegExp('<key>$key</key>\\s*<string>([^<]*)</string>').firstMatch(plist)?[1];

bool _checkIos() {
  print('\niOS: $iosFile');
  final String plist = File(iosFile).readAsStringSync();
  final bool rightApp = _value(plist, 'BUNDLE_ID') == appId;
  final bool hasClient = (_value(plist, 'CLIENT_ID') ?? '').isNotEmpty;
  final String scheme = _value(plist, 'REVERSED_CLIENT_ID') ?? '';
  _line('app $appId', ok: rightApp, fix: 'This file is for another app.');
  _line(
    'client id',
    ok: hasClient && scheme.isNotEmpty,
    fix: 'Turn on Google in Firebase > Authentication > Sign-in method, then download again.',
  );
  if (rightApp && hasClient && scheme.isNotEmpty) {
    _writeScheme(scheme);
    _line('way back to the app in $linkFile', ok: true, fix: '');
    return true;
  }
  return false;
}

/// Google returns to the app through this address. Info.plist reads it from a
/// private file, so the client id stays out of git.
void _writeScheme(String scheme) => File(linkFile).writeAsStringSync(
  '// Private, not in git. Written by tool/google_setup.dart\n'
  'GOOGLE_RETURN_LINK = $scheme\n',
);
