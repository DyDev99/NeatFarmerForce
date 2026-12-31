import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/data/sample_farms.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Draw the border at home, or walk around the land with the phone.
///
/// Without a [farmId] the corners go back to the page that asked for them.
class BorderWayPage extends StatelessWidget {
  const BorderWayPage({super.key, this.farmId});

  final String? farmId;

  Future<void> _go(BuildContext context, AppRoute route) async {
    final Object? corners = await context.open(route, arguments: farmId);
    if (corners != null && context.mounted) {
      context.back(corners);
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('Mark your land'),
    subtitle: context.tr('The app measures it for you'),
    bodyGap: AppSpacing.md,
    footer: <Widget>[
      AppButton.text(label: context.tr('Do this later'), expand: true, onPressed: context.back),
    ],
    children: <Widget>[
      _WayCard(
        title: context.tr('Draw it on the map'),
        text: context.tr('Tap each corner. You can do this at home.'),
        walking: false,
        onTap: () => _go(context, AppRoute.drawBorder),
      ),
      _WayCard(
        title: context.tr('Walk around it'),
        text: context.tr('Carry the phone and stop at each corner.'),
        walking: true,
        onTap: () => _go(context, AppRoute.walkBorder),
      ),
      NoteBox(text: context.tr('This is for planning your work. It is not a land title.')),
    ],
  );
}

class _WayCard extends StatelessWidget {
  const _WayCard({
    required this.title,
    required this.text,
    required this.walking,
    required this.onTap,
  });

  final String title;
  final String text;
  final bool walking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceMuted,
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(40),
      topRight: Radius.circular(8),
      bottomLeft: Radius.circular(8),
      bottomRight: Radius.circular(40),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 160,
            child: ExcludeSemantics(child: _WayPicture(walking: walking)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Row(
              spacing: AppSpacing.sm,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: context.text.titleLarge),
                      Text(
                        text,
                        style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
                      ),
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

class _WayPicture extends StatelessWidget {
  const _WayPicture({required this.walking});

  final bool walking;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: FarmMap(
      center: centerOf(SampleBorders.rice),
      zoom: 17.75,
      source: MapSource.picture,
      overlay: (BuildContext context, MapView view) {
        final List<Offset> corners = SampleBorders.rice.map(view.toScreen).toList();
        if (!walking) {
          return <Widget>[
            BorderShape(BorderPainter(corners: corners, closed: true)),
            Positioned(
              left: corners[1].dx - 12,
              top: corners[1].dy,
              child: const Icon(Icons.touch_app, size: 46, color: Colors.white),
            ),
          ];
        }
        final Offset here = (corners[2] + corners[3]) / 2;
        return <Widget>[
          BorderShape(
            BorderPainter(
              corners: <Offset>[...corners.take(3), here],
              closed: false,
              fillOpacity: 0,
              dotRadius: 0,
            ),
          ),
          Positioned(left: here.dx - 26, top: here.dy - 26, child: const WalkerDot()),
        ];
      },
    ),
  );
}

/// Where the farmer stands.
class WalkerDot extends StatelessWidget {
  const WalkerDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      color: AppLook.light.palette.primary,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: const Icon(AppIcons.walk, color: Colors.white, size: 30),
  );
}
