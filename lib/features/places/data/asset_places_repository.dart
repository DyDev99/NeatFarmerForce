import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:nff_farmer_app/features/places/domain/place.dart';

/// Reads the places that come with the app, so they work without internet.
class AssetPlacesRepository implements PlacesRepository {
  const AssetPlacesRepository();

  static const String file = 'assets/geo/kh_geo_seed_v2.json';

  /// Where each place lies. The sources are named in the file.
  static const String boundsFile = 'assets/geo/kh_geo_bounds_v1.json';

  @override
  Future<PlaceBook> load() async =>
      // Over 16 000 places: read them apart, so the first page stays smooth.
      compute(PlaceBook.parse, (
        await rootBundle.loadString(file, cache: false),
        await rootBundle.loadString(boundsFile, cache: false),
      ));
}
