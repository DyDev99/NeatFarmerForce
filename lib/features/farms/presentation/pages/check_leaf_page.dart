import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/shared.dart';

enum _Leaf {
  spot(
    'Brown spots',
    'Look at five more plants. If most have spots, show a photo to an adviser before you buy medicine.',
  ),
  yellow(
    'Yellow tips',
    'Often the plant wants food or water. Look at the soil first, then ask an adviser.',
  ),
  holes(
    'Eaten holes',
    'Look under the leaves for worms, early in the morning. Take them off by hand if there are few.',
  ),
  ok('Healthy', 'This leaf looks fine. Look again in a few days.');

  const _Leaf(this.label, this.advice);

  final String label;
  final String advice;
}

/// Four pictures to compare a leaf with. General advice, not a diagnosis.
class CheckLeafPage extends StatefulWidget {
  const CheckLeafPage({super.key});

  @override
  State<CheckLeafPage> createState() => _CheckLeafPageState();
}

class _CheckLeafPageState extends State<CheckLeafPage> {
  _Leaf _chosen = _Leaf.spot;

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('Which looks like yours?'),
    subtitle: context.tr('Compare the leaf with these pictures'),
    footer: <Widget>[
      AppButton(
        label: context.tr('Send a photo to an adviser'),
        icon: AppIcons.camera,
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => AppToast.show(context, context.tr('The camera comes in the next step')),
      ),
    ],
    children: <Widget>[
      ResponsiveGrid(
        minItemWidth: 140,
        maxColumns: 2,
        children: <Widget>[
          for (final _Leaf leaf in _Leaf.values)
            PictureTile(
              height: 140,
              selected: leaf == _chosen,
              onTap: () => setState(() => _chosen = leaf),
              label: context.tr(leaf.label),
              picture: SizedBox(
                height: 64,
                child: AppPicture(
                  'assets/pictures/leaf_${leaf.name}.svg',
                  size: 128,
                  ground: false,
                ),
              ),
            ),
        ],
      ),
      const Gap(20),
      Semantics(
        liveRegion: true,
        child: NoteBox(title: context.tr(_chosen.label), text: context.tr(_chosen.advice)),
      ),
    ],
  );
}
