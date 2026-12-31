import 'package:nff_farmer_app/core/core.dart';

/// The big rounded panel at the top of a page. One corner is cut like a leaf.
class HeroPanel extends StatelessWidget {
  const HeroPanel({
    required this.height,
    required this.child,
    super.key,
    this.color,
    this.corner = 96,
  });

  final double height;
  final Color? color;
  final double corner;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.only(
      bottomLeft: const Radius.circular(8),
      bottomRight: Radius.circular(corner),
    ),
    child: Container(height: height, color: color, child: child),
  );
}

/// A photo that fills a [HeroPanel]. It gets lower on short phones, so the
/// text below stays in view.
class HeroPhoto extends StatelessWidget {
  const HeroPhoto({
    required this.asset,
    required this.label,
    super.key,
    this.height = 392,
    this.alignment = Alignment.center,
    this.overlay = const <Widget>[],
  });

  final String asset;

  /// Says what the photo shows, for screen readers.
  final String label;
  final double height;
  final Alignment alignment;
  final List<Widget> overlay;

  @override
  Widget build(BuildContext context) => HeroPanel(
    height: heroHeight(context, height),
    child: Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(asset, fit: BoxFit.cover, alignment: alignment, semanticLabel: label),
        ...overlay,
      ],
    ),
  );
}

/// [wanted] on a phone 844 points high, less on shorter ones.
double heroHeight(BuildContext context, double wanted) =>
    wanted * (MediaQuery.sizeOf(context).height / 844).clamp(.5, 1.1);
