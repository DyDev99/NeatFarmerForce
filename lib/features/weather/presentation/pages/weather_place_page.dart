import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/choose_place.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Sets where a farm is, for its weather.
class WeatherPlacePage extends StatelessWidget {
  const WeatherPlacePage({required this.farmId, super.key});

  final String? farmId;

  @override
  Widget build(BuildContext context) {
    final Farm? farm = context.select((FarmsCubit c) => c.state.byId(farmId));
    return AppPage(
      title: context.tr('Set the place'),
      subtitle: farm?.title(context),
      children: <Widget>[ChoosePlace(farm: farm, onDone: context.back)],
    );
  }
}
