import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What to prepare for. Shown only when something is coming.
class HintCard extends StatelessWidget {
  const HintCard({required this.hints, super.key});

  final List<WeatherHint> hints;

  @override
  Widget build(BuildContext context) {
    final ToneColors tone = context.tone(AppTone.warning);
    final DateTime now = AppClock.cambodia();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: tone.solid, borderRadius: context.shape.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: <Widget>[
              for (final WeatherHint h in hints)
                MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      Icon(
                        switch (h.kind) {
                          HintKind.heavyRain => AppIcons.waterDrop,
                          HintKind.storm => AppIcons.storm,
                          HintKind.wind => AppIcons.wind,
                          HintKind.heat => AppIcons.heat,
                        },
                        size: AppIcons.lg,
                        color: tone.onSolid,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              context.words(h.title(now)),
                              style: context.text.titleLarge!.copyWith(color: tone.onSolid),
                            ),
                            Text(
                              context.words(h.text),
                              style: context.text.bodyLarge!.copyWith(color: tone.onSolid),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Text(
          context.tr('A hint from the forecast, not an official warning.'),
          style: context.text.bodyMedium,
        ),
      ],
    );
  }
}

/// The free service that calls farmers before floods and storms.
class CallCard extends StatelessWidget {
  const CallCard({super.key});

  static const String number = '1294';

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: BoxDecoration(
      color: context.colors.surfaceMuted,
      borderRadius: context.shape.control,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: <Widget>[
        Text(
          context.tr('Free flood and storm calls: {number}', <String, Object>{'number': number}),
          style: context.text.titleMedium,
        ),
        AppButton.outlined(
          label: context.tr('Call {number}', <String, Object>{'number': number}),
          icon: AppIcons.phone,
          expand: true,
          onPressed: () => context.openOutside(
            Uri(scheme: 'tel', path: number),
            context.tr('Free flood and storm calls: {number}', <String, Object>{'number': number}),
          ),
        ),
      ],
    ),
  );
}
