import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:nff_farmer_app/app/app.dart';
import 'package:nff_farmer_app/core/dependency_injection/feature_module.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';
import 'package:nff_farmer_app/features/account/data/firebase_google_accounts.dart';
import 'package:nff_farmer_app/features/account/data/mock_google_accounts.dart';
import 'package:nff_farmer_app/features/farms/data/gps_location.dart';
import 'package:nff_farmer_app/features/farms/data/sample_location.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/features/sync/data/background_sync.dart';

/// Firebase is set up for Android and iOS.
bool get _onPhone =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // A phone starts empty and keeps the farmer's own data in SQLite. Anywhere
  // else shows sample data in memory.
  // Phones have a real map and GPS. Anywhere else shows the sample picture.
  configureDependencies(
    mode: _onPhone ? DataMode.local : DataMode.mock,
    google: _onPhone ? FirebaseGoogleAccounts() : const MockGoogleAccounts(),
    map: switch (defaultTargetPlatform) {
      TargetPlatform.iOS when _onPhone => MapSource.google,
      // `MapSource.google` works here too, once Google accepts ANDROID_MAP_KEY.
      TargetPlatform.android when _onPhone => MapSource.satellite,
      _ => MapSource.picture,
    },
    location: _onPhone ? const GpsLocation() : const SampleLocation(),
  );
  runApp(const FarmerApp());
  if (_onPhone) {
    unawaited(planBackgroundSync());
  }
}
