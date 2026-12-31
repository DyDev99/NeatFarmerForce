import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/layout/hero_panel.dart';

/// A rice plant on dark green, for good moments.
class PlantPanel extends StatelessWidget {
  const PlantPanel({required this.picture, super.key});

  final String picture;

  @override
  Widget build(BuildContext context) {
    final double height = heroHeight(context, 392);
    return HeroPanel(
      height: height,
      color: AppLook.light.palette.primary,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Image.asset(picture, height: height * .82, excludeFromSemantics: true),
        ),
      ),
    );
  }
}
