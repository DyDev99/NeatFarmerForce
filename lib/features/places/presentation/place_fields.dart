import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Province, district, commune, village. Each list opens after the one above
/// it is chosen. [code] is the smallest place chosen so far, or empty.
class PlaceFields extends StatelessWidget {
  const PlaceFields({
    required this.code,
    required this.onChanged,
    super.key,
    this.deepest = PlaceLevel.village,
  });

  final String code;
  final ValueChanged<String> onChanged;

  /// The last list to show.
  final PlaceLevel deepest;

  @override
  Widget build(BuildContext context) {
    final PlaceBook? book = context.watch<PlacesCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: <Widget>[
        for (final PlaceLevel level in PlaceLevel.values)
          if (level.index <= deepest.index && code.length >= level.codeLength - 2)
            _field(context, level, book?.inside(code.substring(0, level.codeLength - 2))),
      ],
    );
  }

  Widget _field(BuildContext context, PlaceLevel level, List<Place>? places) {
    return AppSearchableDropdown<String>(
      // A new parent starts an empty field.
      key: ValueKey<String>('${level.name} ${code.substring(0, level.codeLength - 2)}'),
      label: context.tr(labelOf(level, places ?? const <Place>[])),
      hint: context.tr('Search and choose'),
      enabled: places != null,
      value: level.codeIn(code),
      options: optionsOf(context, places ?? const <Place>[]),
      // The same choice again keeps the smaller places below it.
      onChanged: (String picked) {
        if (picked != level.codeIn(code)) {
          onChanged(picked);
        }
      },
    );
  }

  /// The other language is shown too, so both can be searched.
  static List<AppOption<String>> optionsOf(BuildContext context, List<Place> places) {
    final AppLanguage language = LanguageScope.of(context);
    return <AppOption<String>>[
      for (final Place p in places)
        AppOption<String>(
          value: p.code,
          label: p.name(language),
          description: switch (language) {
            AppLanguage.khmer => p.english,
            AppLanguage.chinese when p.name(language) != p.english => '${p.english} · ${p.khmer}',
            _ => p.khmer,
          },
        ),
    ];
  }

  /// Phnom Penh has khans and sangkats in place of districts and communes.
  static String labelOf(PlaceLevel level, List<Place> places) {
    final Set<String?> units = <String?>{for (final Place p in places) p.unit};
    return level != PlaceLevel.province && units.length == 1
        ? units.single ?? level.label
        : level.label;
  }
}
