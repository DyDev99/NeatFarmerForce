import 'dart:convert';

import 'package:nff_farmer_app/core/localization/app_language.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';

/// A province, district, commune or village with its official code.
///
/// Codes grow with each level: `21` is a province, `2101` a district in it,
/// `210101` a commune and `21010101` a village.
class Place {
  const Place({required this.code, required this.english, required this.khmer, this.unit});

  factory Place.fromJson(Map<String, Object?> json) => Place(
    code: json['c']! as String,
    english: json['en']! as String,
    khmer: json['km']! as String,
    unit: json['u'] as String?,
  );

  final String code;
  final String english;
  final String khmer;

  /// What kind of place, such as `District` or `Khan`. Null for villages.
  final String? unit;

  String name(AppLanguage language) => language == AppLanguage.khmer ? khmer : english;
}

enum PlaceLevel {
  province('Province', 2),
  district('District', 4),
  commune('Commune', 6),
  village('Village', 8);

  const PlaceLevel(this.label, this.codeLength);

  final String label;
  final int codeLength;

  /// The part of [code] that names this level, or null when it stops earlier.
  String? codeIn(String code) => code.length < codeLength ? null : code.substring(0, codeLength);
}

/// Every place in Cambodia, from `assets/geo/kh_geo_seed_v2.json`.
class PlaceBook {
  PlaceBook(Iterable<Place> places, {this.areas = const <String, List<MapPoint>>{}}) {
    for (final Place place in places) {
      _byCode[place.code] = place;
      (_inside[place.code.substring(0, place.code.length - 2)] ??= <Place>[]).add(place);
    }
  }

  /// Reads the names and the bounds, both as JSON.
  factory PlaceBook.parse((String names, String bounds) source) {
    final Map<String, Object?> json = jsonDecode(source.$1) as Map<String, Object?>;
    final Map<String, Object?> bounds =
        (jsonDecode(source.$2) as Map<String, Object?>)['bounds']! as Map<String, Object?>;
    return PlaceBook(
      <Place>[
        for (final String level in const <String>['provinces', 'districts', 'communes', 'villages'])
          for (final Object? place in json[level]! as List<Object?>)
            Place.fromJson(place! as Map<String, Object?>),
      ],
      areas: bounds.map((String code, Object? box) {
        final List<double> d = <double>[
          for (final Object? v in box! as List<Object?>) (v! as num).toDouble(),
        ];
        return MapEntry<String, List<MapPoint>>(code, <MapPoint>[
          MapPoint(d[0], d[1]),
          MapPoint(d[2], d[3]),
        ]);
      }),
    );
  }

  /// All provinces and districts and almost all communes.
  final Map<String, List<MapPoint>> areas;
  final Map<String, Place> _byCode = <String, Place>{};
  final Map<String, List<Place>> _inside = <String, List<Place>>{};

  Place? find(String code) => _byCode[code];

  /// Two corners, south west and north east, around [code], or around the
  /// smallest place it lies in that is known.
  List<MapPoint>? areaOf(String code) {
    for (final PlaceLevel level in PlaceLevel.values.reversed) {
      final List<MapPoint>? area = areas[level.codeIn(code)];
      if (area != null) {
        return area;
      }
    }
    return null;
  }

  /// The places one level below [code]. An empty code gives the provinces.
  List<Place> inside(String code) => _inside[code] ?? const <Place>[];
}

abstract interface class PlacesRepository {
  Future<PlaceBook> load();
}
