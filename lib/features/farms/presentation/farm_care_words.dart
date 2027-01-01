import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/home/presentation/cubit/jobs_cubit.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';

extension FarmCareOf on BuildContext {
  /// How [farm] is today. The page builds again when the diary
  /// or the weather changes.
  FarmCare careOf(Farm farm) {
    final DateTime now = AppClock.now();
    return FarmCare.of(
      farm,
      watch<DiaryCubit>().state.records,
      now,
      ticks: watch<JobsCubit>().state,
      rainMm: watch<WeatherCubit>().state.at(farm.place)?.rainSoon(AppClock.cambodia()) ?? 0,
    );
  }

  /// Opens the diary form for [task]. Saving it ends the task.
  Future<Object?> recordTask(FarmTask task) =>
      open(AppRoute.recordDetails, arguments: (kind: task.need.work, farmId: task.farm.id));
}

extension FarmCareWords on FarmCare {
  AppTone get tone => isGood ? AppTone.success : AppTone.warning;
}
