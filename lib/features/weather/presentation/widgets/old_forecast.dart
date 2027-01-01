import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Older than a day: no advice, and a way to get a new one.
class OldForecast extends StatelessWidget {
  const OldForecast({required this.farm, super.key});

  final Farm? farm;

  @override
  Widget build(BuildContext context) {
    final bool online = context.watch<SyncCubit>().state.online;
    final WeatherCubit weather = context.watch<WeatherCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: <Widget>[
        NoteBox(
          title: context.tr(online ? 'Old forecast' : 'No internet. Old forecast'),
          text: context.tr(
            'Do not spray or dry grain by it. Look at the sky and ask your neighbors.',
          ),
        ),
        AppButton(
          label: context.tr('Try again'),
          size: AppButtonSize.large,
          expand: true,
          loading: weather.state.statusAt(farm?.place) == LoadStatus.loading,
          onPressed: weather.load,
        ),
      ],
    );
  }
}
