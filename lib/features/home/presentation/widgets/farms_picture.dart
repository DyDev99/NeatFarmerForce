import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';

/// The drawn land with a label for the first three farms.
class FarmsPicture extends StatelessWidget {
  const FarmsPicture({required this.farms, super.key});

  final List<Farm> farms;

  /// Places for labels on the picture, which is 390 x 216.
  static const List<Offset> _places = <Offset>[Offset(20, 92), Offset(232, 40), Offset(212, 146)];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final double zoom = box.maxWidth / 390;
      return SizedBox(
        height: 216 * zoom,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const LandPicture(asset: 'assets/images/home_map.webp'),
            for (final (int i, Farm farm) in farms.take(3).indexed)
              Positioned(
                left: _places[i].dx * zoom,
                top: _places[i].dy * zoom,
                child: _FarmLabel(
                  farm: farm,
                  maxWidth: box.maxWidth - _places[i].dx * zoom - 8,
                  // The third place is small, so it shows only the name.
                  showStatus: i < 2,
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// The picture gets darker with the dark theme.
class LandPicture extends StatelessWidget {
  const LandPicture({required this.asset, super.key});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.theme.brightness == Brightness.dark;
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      color: dark ? const Color(0xFF9AA79A) : null,
      colorBlendMode: dark ? BlendMode.modulate : null,
    );
  }
}

class _FarmLabel extends StatelessWidget {
  const _FarmLabel({required this.farm, required this.maxWidth, required this.showStatus});

  final Farm farm;
  final double maxWidth;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final Color tone = context.tone(farm.tone).solid;
    return Material(
      color: context.scheme.surface,
      borderRadius: context.shape.small,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.open(AppRoute.farm, arguments: farm.id),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 44, maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(farm.title(context), style: context.text.titleSmall),
                ),
                if (showStatus)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xxs,
                    children: <Widget>[
                      if (farm.status == FarmStatus.needsWater)
                        Icon(AppIcons.waterDrop, size: 16, color: tone),
                      Flexible(
                        child: Text(
                          context.tr(farm.status.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall!.copyWith(color: tone),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Land without farms, with a dashed place for the first one.
class EmptyLandPicture extends StatelessWidget {
  const EmptyLandPicture({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) {
      final double zoom = box.maxWidth / 390;
      return SizedBox(
        height: 300 * zoom,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const LandPicture(asset: 'assets/images/home_map_empty.webp'),
            Positioned(
              left: 20 * zoom,
              top: 76 * zoom,
              width: 172 * zoom,
              height: 116 * zoom,
              child: Material(
                color: context.scheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: context.shape.card,
                  side: BorderSide(color: context.scheme.primary, width: 3),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.open(AppRoute.land),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: <Widget>[
                          Icon(AppIcons.add, size: 36, color: context.colors.heading),
                          Text(
                            context.tr('Your first farm'),
                            style: context.text.titleMedium!.copyWith(
                              color: context.colors.heading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
