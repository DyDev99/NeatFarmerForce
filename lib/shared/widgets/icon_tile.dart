import 'package:nff_farmer_app/core/core.dart';

/// An icon on a soft square. The shared start of rows and cards.
class IconTile extends StatelessWidget {
  const IconTile({required this.icon, super.key, this.tone = AppTone.brand, this.size = 44});

  final IconData icon;
  final AppTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = context.tone(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: colors.soft, borderRadius: context.shape.small),
      child: Icon(icon, size: size * .5, color: colors.onSoft),
    );
  }
}
