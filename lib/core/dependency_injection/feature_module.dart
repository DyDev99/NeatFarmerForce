import 'package:get_it/get_it.dart';

/// Where repositories read and write.
enum DataMode {
  /// Sample data in memory. The default while the UI is being designed.
  mock,

  /// Drift on SQLite, on the device.
  local,
}

/// Each feature registers its own objects, so a feature can be added or
/// removed by changing one line in `injector.dart`.
abstract interface class FeatureModule {
  void register(GetIt locator, DataMode mode);
}
