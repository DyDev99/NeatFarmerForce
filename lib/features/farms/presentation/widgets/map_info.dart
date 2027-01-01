import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What a farmer can see on a map, and what it means.
enum MapSign {
  field('Your field', 'A colored area with a thick line. You drew it yourself.'),
  place('Farm place', 'A pin shows only where the farm is, not how big it is.'),
  lines(
    'Province and district lines',
    'Thin white dashes that help you find your way. They may not be exact, and some are missing.',
  ),
  me('Where you are', 'A blue dot, after you tap "Me" on the map.');

  const MapSign(this.label, this.text);

  final String label;
  final String text;
}

/// Tells what the map is for, and what it is not.
Future<void> showMapInfo(BuildContext context) => AppBottomSheet.show<void>(
  context,
  title: context.tr('About this map'),
  builder: (BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: <Widget>[
      NoteBox(
        text: context.tr(
          'This map is designed to help farmers identify and mark the locations of their farms and agricultural fields. The displayed boundaries are for general reference and farming organization only. They do not represent official government administrative boundaries or legally recognized land ownership.',
        ),
      ),
      for (final MapSign sign in MapSign.values)
        MergeSemantics(
          child: Row(
            spacing: 14,
            children: <Widget>[
              MapSignPicture(sign, size: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(context.tr(sign.label), style: context.text.titleMedium),
                    Text(context.tr(sign.text), style: context.text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      Text(
        context.tr('Province and district lines: {source}', const <String, Object>{
          'source': '© OpenStreetMap contributors, ODbL',
        }),
        style: context.text.bodySmall,
      ),
    ],
  ),
  footer: (BuildContext context) => AppButton(
    label: context.tr('Close'),
    size: AppButtonSize.large,
    expand: true,
    onPressed: context.back,
  ),
);

/// The round ⓘ on top of a map.
class MapInfoButton extends StatelessWidget {
  const MapInfoButton({super.key});

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: AppIcons.info,
    label: context.tr('About this map'),
    onPressed: () => showMapInfo(context),
  );
}

/// The signs side by side under a map. A tap explains them.
class MapLegend extends StatelessWidget {
  const MapLegend({required this.signs, super.key});

  final List<MapSign> signs;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: () => showMapInfo(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: <Widget>[
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: 6,
              children: <Widget>[
                for (final MapSign sign in signs)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: <Widget>[
                      MapSignPicture(sign, size: 26),
                      Flexible(child: Text(context.tr(sign.label), style: context.text.titleSmall)),
                    ],
                  ),
              ],
            ),
            Text(
              context.tr('For your farm work. Not an official map.'),
              style: context.text.bodyMedium,
            ),
          ],
        ),
      ),
    ),
  );
}

/// A small sample of a sign, on the green of the land.
class MapSignPicture extends StatelessWidget {
  const MapSignPicture(this.sign, {required this.size, super.key});

  final MapSign sign;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size * 1.25,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF4E6B45),
        borderRadius: BorderRadius.circular(size / 6),
      ),
      child: switch (sign) {
        MapSign.place => Center(
          child: CropPinPicture(crop: Crop.rice, size: size * .72),
        ),
        MapSign.me => const Center(child: MeDotPicture(size: 16)),
        MapSign.field => CustomPaint(
          painter: BorderPainter(
            corners: <Offset>[
              for (final Offset o in const <Offset>[
                Offset(.22, .25),
                Offset(1.02, .18),
                Offset(1.05, .78),
                Offset(.16, .82),
              ])
                o * size,
            ],
            closed: true,
            fillOpacity: .4,
            dotRadius: 0,
            width: 2.5,
          ),
        ),
        MapSign.lines => const CustomPaint(painter: _DashPainter()),
      },
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final double x = size.width * (.08 + i * .24);
      canvas.drawLine(
        Offset(x, size.height * (.7 - i * .1)),
        Offset(x + size.width * .12, size.height * (.65 - i * .1)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}
