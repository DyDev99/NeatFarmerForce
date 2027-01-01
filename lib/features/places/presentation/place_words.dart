import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';

extension PlaceWords on PlaceBook {
  /// `Ou Thum Village, Banteay Neang Commune, Mongkol Borei District, Banteay
  /// Meanchey Province`, as far as [code] goes. Khmer puts the kind first,
  /// Chinese the biggest place.
  /// Null when nothing is known.
  String? fullName(BuildContext context, String code) {
    final AppLanguage language = LanguageScope.of(context);
    final List<String> parts = <String>[
      for (final PlaceLevel level in PlaceLevel.values.reversed)
        if (find(level.codeIn(code) ?? '') case final Place place)
          if (language == AppLanguage.khmer)
            '${context.tr(place.unit ?? level.label)}${place.khmer}'
          else if (language == AppLanguage.chinese)
            place.unit == 'Capital'
                ? place.name(language)
                : '${place.name(language)}${context.tr(place.unit ?? level.label)}'
          else if (place.unit == 'Capital')
            place.english
          else
            '${place.english} ${place.unit ?? level.label}',
    ];
    if (parts.isEmpty) {
      return null;
    }
    return switch (language) {
      AppLanguage.khmer => parts.join(' '),
      AppLanguage.chinese => parts.reversed.join(' '),
      AppLanguage.english => parts.join(', '),
    };
  }
}
