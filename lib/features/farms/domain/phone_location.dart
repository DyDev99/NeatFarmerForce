import 'package:equatable/equatable.dart';

import 'package:nff_farmer_app/core/utilities/geometry.dart';

/// Where the phone is, and how many metres that can be wrong.
class LocationFix extends Equatable {
  const LocationFix(this.point, {required this.accuracy});

  final MapPoint point;
  final double accuracy;

  @override
  List<Object?> get props => <Object?>[point, accuracy];
}

/// Why the place is not known, in words for the farmer.
enum LocationProblem implements Exception {
  off('Location is off. Turn it on in the phone settings.'),
  notAllowed('The app may not see where you are. Allow it in the phone settings.'),
  notFound('Your place was not found. Go outside and try again.');

  const LocationProblem(this.message);

  final String message;
}

abstract interface class PhoneLocation {
  /// The place of the phone, again after each step. Asks for permission first.
  ///
  /// Ends with a [LocationProblem] when it does not work.
  Stream<LocationFix> watch();
}
