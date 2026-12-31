import 'package:flutter/foundation.dart';

import 'package:nff_farmer_app/app/app.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';
import 'package:nff_farmer_app/features/account/data/firebase_google_accounts.dart';
import 'package:nff_farmer_app/features/account/data/mock_google_accounts.dart';
import 'package:nff_farmer_app/features/farms/data/gps_location.dart';
import 'package:nff_farmer_app/features/farms/data/sample_location.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';

/// Firebase is set up for Android and iOS.
bool get _onPhone =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Sample data in memory. Use `configureDependencies(mode: DataMode.local)`
  // to start empty and keep everything in SQLite on the phone.
  // Google Maps and GPS are set up for iOS only so far.
  final bool iPhone = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  configureDependencies(
    keepFarms: _onPhone,
    google: _onPhone ? FirebaseGoogleAccounts() : const MockGoogleAccounts(),
    map: iPhone ? MapSource.google : MapSource.picture,
    location: iPhone ? const GpsLocation() : const SampleLocation(),
  );
  runApp(const FarmerApp());
}
