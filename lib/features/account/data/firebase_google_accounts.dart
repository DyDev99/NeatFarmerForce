import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';

/// Google sign in through Firebase, on Android and iOS.
///
/// Reads `android/app/google-services.json` and
/// `ios/Runner/GoogleService-Info.plist`. Both must hold a Google client id:
/// see `docs/GOOGLE_SIGN_IN.md`.
class FirebaseGoogleAccounts implements GoogleAccounts {
  static const Duration _wait = Duration(seconds: 15);

  Future<void>? _ready;

  /// Firebase starts with the first use, so the app opens without waiting.
  Future<void> _start() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    // Without a client id the Google library closes the whole app on iOS.
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        (Firebase.app().options.iosClientId ?? '').isEmpty) {
      throw const GoogleSignInFailure(
        GoogleProblem.notSetUp,
        'GoogleService-Info.plist has no CLIENT_ID',
      );
    }
    await GoogleSignIn.instance.initialize();
  }

  Future<void> _startOnce() async {
    try {
      await (_ready ??= _start());
    } on Object {
      _ready = null;
      rethrow;
    }
  }

  @override
  Future<GooglePerson?> choose() async {
    try {
      await _startOnce().timeout(_wait);
      // The farmer chooses here, so this has no time limit.
      final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
      final UserCredential result = await FirebaseAuth.instance
          .signInWithCredential(
            GoogleAuthProvider.credential(idToken: account.authentication.idToken),
          )
          .timeout(_wait);
      return GooglePerson(
        name: result.user?.displayName ?? account.displayName ?? '',
        email: result.user?.email ?? account.email,
        idToken: account.authentication.idToken,
        accessToken: await _accessToken(account),
      );
    } on TimeoutException {
      throw const GoogleSignInFailure(GoogleProblem.noInternet, 'No answer in time');
    } on GoogleSignInException catch (e) {
      final GoogleSignInFailure? failure = _fromGoogle(e);
      _log(failure ?? e);
      if (failure == null) {
        return null;
      }
      throw failure;
    } on FirebaseException catch (e) {
      final GoogleSignInFailure failure = GoogleSignInFailure(switch (e.code) {
        'network-request-failed' => GoogleProblem.noInternet,
        'operation-not-allowed' || 'app-not-authorized' => GoogleProblem.notSetUp,
        _ => GoogleProblem.failed,
      }, '${e.code}: ${e.message}');
      _log(failure);
      throw failure;
    } on PlatformException catch (e) {
      final GoogleSignInFailure failure = GoogleSignInFailure(
        GoogleProblem.failed,
        '${e.code}: ${e.message}',
      );
      _log(failure);
      throw failure;
    }
  }

  /// Only when Google gives it without asking the person again.
  static Future<String?> _accessToken(GoogleSignInAccount account) async {
    try {
      final GoogleSignInClientAuthorization? given = await account.authorizationClient
          .authorizationForScopes(const <String>['email', 'profile'])
          .timeout(_wait);
      return given?.accessToken;
    } on Object {
      return null;
    }
  }

  /// Null when the person closed the window.
  static GoogleSignInFailure? _fromGoogle(GoogleSignInException e) => switch (e.code) {
    GoogleSignInExceptionCode.canceled => null,
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError => GoogleSignInFailure(
      GoogleProblem.notSetUp,
      e.description,
    ),
    _ => GoogleSignInFailure(GoogleProblem.failed, '${e.code.name}: ${e.description}'),
  };

  /// Android also reports a wrong SHA-1 as "canceled", so that is logged too.
  static void _log(Object problem) => debugPrint('Google sign in: $problem');

  @override
  Future<void> signOut() async {
    try {
      await _startOnce();
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn.instance.signOut();
    } on Object catch (e) {
      // Signing out of the app must work without Google.
      _log(e);
    }
  }
}
