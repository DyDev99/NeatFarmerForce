import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/map_info.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';

/// The white panel that rises over the lower edge of a map.
class MapSheet extends StatelessWidget {
  const MapSheet({required this.child, super.key});

  /// How much of the map it covers.
  static const double overlap = 28;

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0, -overlap),
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      decoration: BoxDecoration(color: context.scheme.surface, borderRadius: context.shape.sheet),
      child: child,
    ),
  );
}

/// The green bar over a map that tells what to do next.
class MapGuide extends StatelessWidget {
  const MapGuide({required this.text, required this.onBack, super.key});

  final String text;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 12, 12, 12),
    decoration: BoxDecoration(
      color: context.scheme.primary,
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(6),
        bottomRight: Radius.circular(40),
      ),
    ),
    child: Row(
      spacing: AppSpacing.xxs,
      children: <Widget>[
        IconButton(
          onPressed: onBack,
          tooltip: context.tr('Back'),
          color: context.scheme.onPrimary,
          constraints: const BoxConstraints.tightFor(
            width: AppSpacing.touch,
            height: AppSpacing.touch,
          ),
          icon: const Icon(AppIcons.back),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  text,
                  style: context.text.titleLarge!.copyWith(color: context.scheme.onPrimary),
                ),
                if (!context.watch<SyncCubit>().state.online)
                  Text(
                    context.tr('No map pictures without internet. You can still mark your land.'),
                    style: context.text.bodyMedium!.copyWith(color: context.scheme.onPrimary),
                  ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: () => showMapInfo(context),
          tooltip: context.tr('About this map'),
          color: context.scheme.onPrimary,
          constraints: const BoxConstraints.tightFor(
            width: AppSpacing.touch,
            height: AppSpacing.touch,
          ),
          icon: const Icon(AppIcons.info),
        ),
      ],
    ),
  );
}
