import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What grows on this land: well, with care, or hardly.
class LandMatchPage extends StatefulWidget {
  const LandMatchPage({required this.land, super.key});

  final LandKind land;

  @override
  State<LandMatchPage> createState() => _LandMatchPageState();
}

class _LandMatchPageState extends State<LandMatchPage> {
  late Crop _crop = widget.land.crops(CropFit.good).first;

  @override
  Widget build(BuildContext context) {
    final String cropName = context.tr(_crop.label);
    final bool isHard = widget.land.fitOf(_crop) == CropFit.hard;
    return AppPage(
      title: context.tr(widget.land.label),
      subtitle: context.tr('What grows on this land'),
      bodyGap: 14,
      footer: <Widget>[
        Semantics(
          liveRegion: true,
          child: NoteBox(
            quiet: true,
            title: cropName,
            text: context.tr(widget.land.reasonFor(_crop)),
          ),
        ),
        AppButton(
          label: isHard
              ? context.tr('Grow it anyway')
              : context.tr('Grow {crop} here', <String, Object>{'crop': cropName.toLowerCase()}),
          size: AppButtonSize.large,
          expand: true,
          onPressed: () =>
              context.open(AppRoute.nameFarm, arguments: (crop: _crop, land: widget.land)),
        ),
      ],
      children: <Widget>[
        for (final CropFit fit in CropFit.values)
          if (widget.land.crops(fit).isNotEmpty)
            _FitGroup(
              fit: fit,
              crops: widget.land.crops(fit),
              selected: _crop,
              onChosen: (Crop c) => setState(() => _crop = c),
            ),
      ],
    );
  }
}

class _FitGroup extends StatelessWidget {
  const _FitGroup({
    required this.fit,
    required this.crops,
    required this.selected,
    required this.onChosen,
  });

  final CropFit fit;
  final List<Crop> crops;
  final Crop selected;
  final ValueChanged<Crop> onChosen;

  @override
  Widget build(BuildContext context) {
    final (String title, IconData icon, Color fill, Color ink) = switch (fit) {
      CropFit.good => (
        'Grows well here',
        AppIcons.check,
        context.tone(AppTone.success).solid,
        context.tone(AppTone.success).onSolid,
      ),
      CropFit.care => (
        'Can grow, with care',
        Icons.priority_high,
        context.colors.accent,
        context.colors.onAccent,
      ),
      CropFit.hard => (
        'Hard on this land',
        AppIcons.close,
        context.tone(AppTone.warning).solid,
        context.tone(AppTone.warning).onSolid,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: <Widget>[
        Row(
          spacing: AppSpacing.xs,
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: fill, borderRadius: context.shape.small),
              child: Icon(icon, size: 18, color: ink),
            ),
            Expanded(
              child: Text(
                context.tr(title),
                style: context.text.titleMedium!.copyWith(color: context.colors.heading),
              ),
            ),
          ],
        ),
        ResponsiveGrid(
          minItemWidth: 76,
          gap: AppSpacing.xs,
          children: <Widget>[
            for (final Crop crop in crops)
              PictureTile(
                small: true,
                height: 88,
                picture: AppPicture(crop.picture, size: 42),
                label: context.tr(crop.label),
                selected: crop == selected,
                onTap: () => onChosen(crop),
              ),
          ],
        ),
      ],
    );
  }
}
