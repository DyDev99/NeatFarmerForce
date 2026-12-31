import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/land_kind.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The last step of a new farm: name, planting time and size.
class NameFarmPage extends StatefulWidget {
  const NameFarmPage({required this.crop, required this.land, super.key});

  final Crop crop;
  final LandKind land;

  @override
  State<NameFarmPage> createState() => _NameFarmPageState();
}

class _NameFarmPageState extends State<NameFarmPage> {
  final TextEditingController _name = TextEditingController();
  PlantedWhen _when = PlantedWhen.thisMonth;

  /// In tenths, so that adding never gives 0.30000000000000004.
  int _tenths = 3;
  List<MapPoint> _border = const <MapPoint>[];
  bool _saving = false;

  double get _hectares =>
      _border.isEmpty ? _tenths / 10 : double.parse(polygonHectares(_border).toStringAsFixed(2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) {
      _name.text = context.tr(widget.crop.suggestedFarmName);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _step(int by) => setState(() {
    _tenths = ((_hectares * 10).round() + by).clamp(1, 999);
    _border = const <MapPoint>[];
  });

  Future<void> _measure() async {
    final Object? corners = await context.open(AppRoute.borderWay);
    if (corners is List<MapPoint> && mounted) {
      setState(() => _border = corners);
    }
  }

  Future<void> _save({required bool another}) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    final String written = _name.text.trim();
    await context.read<FarmsCubit>().add(
      name: written.isEmpty ? widget.crop.suggestedFarmName : written,
      crop: widget.crop,
      land: widget.land,
      hectares: _hectares,
      planted: _when,
      border: _border,
    );
    if (!mounted) {
      return;
    }
    AppToast.success(context, context.tr('Farm added'));
    if (another) {
      Navigator.of(context)
          .popUntil((Route<Object?> r) => r.settings.name == AppRoute.land.name || r.isFirst);
    } else {
      await context.openFresh(AppRoute.home);
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('Name this farm'),
    bodyGap: AppSpacing.lg,
    footer: <Widget>[
      AppButton(
        label: context.tr('Add this farm'),
        size: AppButtonSize.large,
        expand: true,
        loading: _saving,
        onPressed: () => _save(another: false),
      ),
      AppButton.text(
        label: context.tr('Add another farm too'),
        expand: true,
        onPressed: _saving ? null : () => _save(another: true),
      ),
    ],
    children: <Widget>[
      _CropLine(crop: widget.crop, land: widget.land),
      AppTextField(label: context.tr('What do you call it?'), controller: _name),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: <Widget>[
          Text(context.tr('When did you plant?'), style: context.text.titleLarge),
          ResponsiveGrid(
            minItemWidth: 130,
            maxColumns: 2,
            gap: AppSpacing.xs,
            children: <Widget>[
              for (final PlantedWhen w in PlantedWhen.values)
                OptionButton(
                  label: context.tr(w.label),
                  selected: w == _when,
                  onTap: () => setState(() => _when = w),
                ),
            ],
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: <Widget>[
          Text(context.tr('How big is it?'), style: context.text.titleLarge),
          AppStepper(
            value: AppFormat.hectares(_hectares),
            unit: context.tr('hectares'),
            onLess: () => _step(-1),
            onMore: () => _step(1),
          ),
          if (_border.isNotEmpty) _FieldPicture(border: _border),
          AppButton.outlined(
            label: context.tr(_border.isEmpty ? 'Measure it on the map' : 'Measured on the map'),
            icon: _border.isEmpty ? AppIcons.map : AppIcons.check,
            expand: true,
            onPressed: _measure,
          ),
        ],
      ),
    ],
  );
}

/// The field that was just drawn, on the map.
class _FieldPicture extends StatelessWidget {
  const _FieldPicture({required this.border});

  final List<MapPoint> border;

  @override
  Widget build(BuildContext context) {
    final (MapPoint center, double zoom) = MapView.fit(border, area: const Size(130, 130));
    return ClipRRect(
      borderRadius: context.shape.card,
      child: SizedBox(
        height: 180,
        child: FarmMap(
          center: center,
          zoom: zoom,
          overlay: (BuildContext context, MapView view) => <Widget>[
            BorderShape(BorderPainter(corners: border.map(view.toScreen).toList(), closed: true)),
          ],
        ),
      ),
    );
  }
}

class _CropLine extends StatelessWidget {
  const _CropLine({required this.crop, required this.land});

  final Crop crop;
  final LandKind land;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: context.scheme.primaryContainer,
      borderRadius: context.shape.card,
    ),
    child: Row(
      spacing: 16,
      children: <Widget>[
        AppPicture(crop.picture, size: 60),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(context.tr(crop.label), style: context.text.titleLarge),
              Text(
                context.tr(land.label),
                style: context.text.bodyMedium!.copyWith(color: context.scheme.onPrimaryContainer),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
