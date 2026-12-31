import 'package:flutter_svg/flutter_svg.dart';

import 'package:nff_farmer_app/core/core.dart';

/// A picture from the design. In the dark theme it gets a light ground,
/// because its outlines are dark green.
class AppPicture extends StatelessWidget {
  const AppPicture(this.asset, {super.key, this.size = 52, this.ground = true});

  final String asset;
  final double size;

  /// False where the picture already stands on a light color.
  final bool ground;

  @override
  Widget build(BuildContext context) {
    final bool needsGround = ground && context.theme.brightness == Brightness.dark;
    final Widget picture = SvgPicture.asset(
      asset,
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
    return needsGround
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFDCE9D0),
              borderRadius: BorderRadius.circular(size * .3),
            ),
            child: Padding(
              padding: EdgeInsets.all(size * .08),
              child: SvgPicture.asset(
                asset,
                width: size * .84,
                height: size * .84,
                excludeFromSemantics: true,
              ),
            ),
          )
        : picture;
  }
}

/// The logo with its name, in the colors that fit the ground.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.width = 150, this.onDark});

  final double width;

  /// Null follows the theme.
  final bool? onDark;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    (onDark ?? context.theme.brightness == Brightness.dark)
        ? 'assets/pictures/logo_white.svg'
        : 'assets/pictures/logo.svg',
    width: width,
    semanticsLabel: 'Neat FarmerForce',
  );
}
