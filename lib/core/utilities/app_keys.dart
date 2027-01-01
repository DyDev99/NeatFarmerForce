import 'package:flutter/services.dart';

/// Keys from `environments/dev/.env.dev`. The Android and iOS builds put them
/// into the app, so `flutter run` needs no extra options.
abstract final class AppKeys {
  static const MethodChannel _channel = MethodChannel('nff/keys');

  /// The server that keeps the farms, and its public key. Empty when the build
  /// had none: then everything stays on the phone.
  static Future<(String host, String key)> server() async => (
    await _channel.invokeMethod<String>('serverHost') ?? '',
    await _channel.invokeMethod<String>('serverKey') ?? '',
  );

  /// The key of Esri for the photos on Android. Empty until there is one.
  static Future<String> satellite() async => await _channel.invokeMethod<String>('satellite') ?? '';
}
