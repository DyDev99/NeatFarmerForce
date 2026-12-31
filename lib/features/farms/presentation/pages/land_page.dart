import 'package:flutter_svg/flutter_svg.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class LandPage extends StatelessWidget {
  const LandPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('What is the land like?'),
    subtitle: context.tr('For one farm at a time'),
    bodyGap: 10,
    children: <Widget>[
      for (final LandKind land in LandKind.values) _LandCard(land: land),
      NoteBox(
        title: context.tr('Not sure?'),
        text: context.tr(
          'Wet a handful and squeeze it. Sand falls apart. River soil holds together softly.',
        ),
      ),
    ],
  );
}

class _LandCard extends StatelessWidget {
  const _LandCard({required this.land});

  final LandKind land;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceMuted,
    borderRadius: context.shape.card,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.open(AppRoute.landMatch, arguments: land),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SvgPicture.asset(land.picture, height: 78, fit: BoxFit.cover, excludeFromSemantics: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(context.tr(land.label), style: context.text.titleMedium),
                      Text(context.tr(land.description), style: context.text.bodyMedium),
                    ],
                  ),
                ),
                Icon(AppIcons.chevron, color: context.colors.heading),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
