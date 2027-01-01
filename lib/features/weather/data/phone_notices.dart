import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nff_farmer_app/core/localization/app_language.dart';
import 'package:nff_farmer_app/core/localization/language_scope.dart';
import 'package:nff_farmer_app/core/utilities/app_clock.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_notice.dart';
import 'package:timezone/timezone.dart' as tz;

/// Notifications that the phone shows by itself, also without internet.
class PhoneNotices implements NoticeSender {
  PhoneNotices();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _start() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notice'),
      // Permission is asked later, when the farmer wants it.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  /// One number for each day, so that planning tomorrow's message does not
  /// take today's one off the screen.
  static int _id(DateTime at) => 1000 + at.day;

  @override
  Future<void> plan(
    DateTime at, {
    required AppLanguage language,
    required String title,
    required String text,
  }) async {
    await _start();
    await _plugin.zonedSchedule(
      id: _id(at),
      title: title,
      body: text,
      scheduledDate: tz.TZDateTime.from(AppClock.momentOf(at), tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'weather',
          translate(language, 'Rain and wind'),
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(text),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      // A few minutes later does no harm, and needs no extra permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(DateTime at) async {
    await _start();
    await _plugin.cancel(id: _id(at));
  }

  @override
  Future<bool> isAllowed() async {
    await _start();
    return defaultTargetPlatform == TargetPlatform.iOS
        ? (await _ios?.checkPermissions())?.isEnabled ?? false
        : await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> ask() async {
    await _start();
    return defaultTargetPlatform == TargetPlatform.iOS
        ? await _ios?.requestPermissions(alert: true, sound: true) ?? false
        : await _android?.requestNotificationsPermission() ?? false;
  }
}

/// For tests and the browser: remembers what would be shown.
class MockNotices implements NoticeSender {
  MockNotices({this.allowed = true});

  bool allowed;
  final Map<DateTime, (String title, String text)> planned =
      <DateTime, (String title, String text)>{};

  @override
  Future<void> plan(
    DateTime at, {
    required AppLanguage language,
    required String title,
    required String text,
  }) async => planned[at] = (title, text);

  @override
  Future<void> cancel(DateTime at) async => planned.remove(at);

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> ask() async => allowed = true;
}
