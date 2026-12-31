import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/place_fields.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Province, district and commune side by side, to steer a map.
class PlaceBar extends StatelessWidget {
  const PlaceBar({required this.code, required this.onChanged, super.key});

  /// The smallest place chosen so far, or empty.
  final String code;
  final ValueChanged<String> onChanged;

  /// Villages have no known borders.
  static const List<PlaceLevel> levels = <PlaceLevel>[
    PlaceLevel.province,
    PlaceLevel.district,
    PlaceLevel.commune,
  ];

  @override
  Widget build(BuildContext context) {
    final PlaceBook? book = context.watch<PlacesCubit>().state;
    return Row(
      spacing: AppSpacing.xs,
      children: <Widget>[
        for (final PlaceLevel level in levels) Expanded(child: _button(context, level, book)),
      ],
    );
  }

  Widget _button(BuildContext context, PlaceLevel level, PlaceBook? book) {
    final int above = level.codeLength - 2;
    final List<Place> places = code.length < above
        ? const <Place>[]
        : book?.inside(code.substring(0, above)) ?? const <Place>[];
    final String title = context.tr(PlaceFields.labelOf(level, places));
    final String? chosen = level.codeIn(code);
    final Place? place = chosen == null ? null : book?.find(chosen);
    return OutlinedButton(
      onPressed: places.isEmpty
          ? null
          : () async {
              final String? picked = await showOptionPicker<String>(
                context,
                title: title,
                options: PlaceFields.optionsOf(context, places),
                selected: chosen,
              );
              if (picked != null) {
                onChanged(picked);
              }
            },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, AppSpacing.touch),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        textStyle: context.text.titleSmall,
      ),
      child: Text(
        place?.name(LanguageScope.of(context)) ?? title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        semanticsLabel: place == null ? title : '$title, ${place.name(LanguageScope.of(context))}',
      ),
    );
  }
}
