import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';

/// Someone who stands on the first corner of the sample rice field.
class SampleLocation implements PhoneLocation {
  const SampleLocation();

  @override
  Stream<LocationFix> watch() =>
      Stream<LocationFix>.value(LocationFix(SampleBorders.rice.first, accuracy: 4));
}
