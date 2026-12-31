import 'package:nff_farmer_app/core/utilities/geometry.dart';

/// A place so many metres from a fixed point in Takeo.
MapPoint at(double east, double south) => const MapPoint(11, 104.8).moved(east: east, south: south);
