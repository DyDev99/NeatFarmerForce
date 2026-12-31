import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';

/// The weather of today in one line. Opens the weather tab.
class WeatherStrip extends StatelessWidget {
  const WeatherStrip({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final WeatherReport? report = context.watch<WeatherCubit>().state.report;
    final bool dark = context.theme.brightness == Brightness.dark;
    final Color fill = dark ? context.colors.surfaceMuted : context.scheme.primary;
    final Color ink = dark ? context.scheme.onSurface : context.scheme.onPrimary;
    return Material(
      color: fill,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              spacing: AppSpacing.sm,
              children: <Widget>[
                Icon(Icons.wb_sunny, color: context.colors.accent, size: 26),
                Expanded(
                  child: Text(
                    context.tr(report?.short ?? 'Loading the weather'),
                    style: context.text.bodyMedium!.copyWith(color: ink),
                  ),
                ),
                if (report != null)
                  Text('${report.degrees}°', style: context.text.titleLarge!.copyWith(color: ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
