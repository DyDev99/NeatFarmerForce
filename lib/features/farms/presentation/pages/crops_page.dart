import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class CropsPage extends StatefulWidget {
  const CropsPage({super.key});

  @override
  State<CropsPage> createState() => _CropsPageState();
}

class _CropsPageState extends State<CropsPage> {
  final Set<Crop> _chosen = <Crop>{Crop.rice, Crop.corn, Crop.banana};
  bool _other = false;

  String _goOn(BuildContext context) => switch (_chosen.length + (_other ? 1 : 0)) {
    0 => context.tr('Skip for now'),
    1 => context.tr('Go on with 1 crop'),
    final int n => context.tr('Go on with {n} crops', <String, Object>{'n': n}),
  };

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('What do you grow?'),
    subtitle: context.tr('Choose all that you grow'),
    bodyGap: 10,
    footer: <Widget>[
      AppButton(
        label: _goOn(context),
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => context.open(AppRoute.land),
      ),
    ],
    children: <Widget>[
      ResponsiveGrid(
        minItemWidth: 92,
        maxColumns: 3,
        gap: 10,
        children: <Widget>[
          for (final Crop crop in Crop.values)
            PictureTile(
              picture: AppPicture(crop.picture),
              label: context.tr(crop.label),
              selected: _chosen.contains(crop),
              showCheck: true,
              onTap: () =>
                  setState(() => _chosen.contains(crop) ? _chosen.remove(crop) : _chosen.add(crop)),
            ),
        ],
      ),
      DashedButton(
        label: context.tr('Another crop'),
        icon: _other ? AppIcons.check : AppIcons.add,
        selected: _other,
        onPressed: () => setState(() => _other = !_other),
      ),
    ],
  );
}
