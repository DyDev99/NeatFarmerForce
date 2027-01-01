import 'package:nff_farmer_app/core/core.dart';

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
