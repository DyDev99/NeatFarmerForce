import 'package:geolocator/geolocator.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';

class GpsLocation implements PhoneLocation {
  const GpsLocation();

  @override
  Stream<LocationFix> watch() async* {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationProblem.off;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw LocationProblem.notAllowed;
    }
    try {
      yield* Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
      ).map((Position p) => LocationFix(MapPoint(p.latitude, p.longitude), accuracy: p.accuracy));
    } on LocationServiceDisabledException {
      throw LocationProblem.off;
    } on PermissionDeniedException {
      throw LocationProblem.notAllowed;
    } on PositionUpdateException {
      throw LocationProblem.notFound;
    }
  }
}
