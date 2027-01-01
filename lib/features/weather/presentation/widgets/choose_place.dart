import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/phone_location.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/place_fields.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Where is the land? The phone knows it, or the farmer chooses a district.
/// Both ways are always open, so a refused GPS stops nobody.
class ChoosePlace extends StatefulWidget {
  const ChoosePlace({required this.farm, super.key, this.onDone});

  /// Null asks for the weather of somebody without farms.
  final Farm? farm;
  final VoidCallback? onDone;

  @override
  State<ChoosePlace> createState() => _ChoosePlaceState();
}

class _ChoosePlaceState extends State<ChoosePlace> {
  bool _busy = false;
  LocationProblem? _problem;
  String _code = '';

  Future<void> _save(MapPoint place) async {
    final Farm? farm = widget.farm;
    if (farm == null) {
      await context.read<WeatherCubit>().choosePlace(place);
    } else {
      await context.read<FarmsCubit>().savePosition(farm, place);
    }
    if (mounted) {
      widget.onDone?.call();
    }
  }

  Future<void> _usePhone() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final LocationFix fix = await locator<PhoneLocation>().watch().first.timeout(
        const Duration(seconds: 20),
      );
      if (mounted) {
        await _save(fix.point);
      }
    } on LocationProblem catch (e) {
      _problem = e;
    } on Object {
      _problem = LocationProblem.notFound;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PlaceBook? book = context.watch<PlacesCubit>().state;
    final List<MapPoint>? area = _code.length < PlaceLevel.district.codeLength
        ? null
        : book?.areaOf(_code);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: <Widget>[
        NoteBox(
          quiet: true,
          title: context.tr('Where is your land?'),
          text: context.tr('Then you see the rain, the heat and the wind there.'),
        ),
        AppButton(
          label: context.tr('Use where I am now'),
          icon: AppIcons.locate,
          size: AppButtonSize.large,
          expand: true,
          loading: _busy,
          onPressed: _usePhone,
        ),
        if (_problem case final LocationProblem problem)
          NoteBox(
            title: context.tr(problem.message),
            text: context.tr('You can also choose the place here.'),
          ),
        Text(context.tr('Or choose the place'), style: context.text.titleLarge),
        PlaceFields(
          code: _code,
          deepest: PlaceLevel.district,
          onChanged: (String code) => setState(() => _code = code),
        ),
        if (area != null)
          AppButton(
            label: context.tr('Use this place'),
            icon: AppIcons.check,
            size: AppButtonSize.large,
            expand: true,
            onPressed: () => unawaited(_save(centerOf(area))),
          ),
      ],
    );
  }
}
