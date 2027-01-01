import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/place_words.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_advice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_notice.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_report.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:nff_farmer_app/features/weather/presentation/weather_words.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/choose_place.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/hint_card.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/old_forecast.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/weather_numbers.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/work_rows.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The weather now, then what can I do today, and what is coming?
class WeatherTab extends StatefulWidget {
  const WeatherTab({super.key});

  @override
  State<WeatherTab> createState() => _WeatherTabState();
}

class _WeatherTabState extends State<WeatherTab> {
  String? _farmId;

  @override
  Widget build(BuildContext context) {
    final FarmsState farms = context.watch<FarmsCubit>().state;
    final WeatherState weather = context.watch<WeatherCubit>().state;
    final Farm? farm = farms.byId(_farmId) ?? farms.farms.firstOrNull;
    final WeatherReport? report = weather.at(farm?.place);
    return AppPage(
      title: context.tr('Weather'),
      subtitle: report == null ? null : _subtitle(context, farm, report),
      showBack: false,
      trailing: report == null
          ? null
          : Tooltip(
              message: context.tr('See the month'),
              child: PillButton(
                quiet: true,
                icon: AppIcons.calendar,
                label: context.tr('30 days'),
                onPressed: () => context.open(AppRoute.weatherMonth, arguments: farm?.id),
              ),
            ),
      bodyGap: 20,
      children: <Widget>[
        if (report != null && !report.isOld(AppClock.cambodia()))
          _Part(
            title: context.tr('Now'),
            child: NowNumbers(report: report),
          ),
        if (farms.farms.length > 1)
          _FarmChooser(
            farms: farms.farms,
            chosen: farm!,
            onChosen: (Farm f) => setState(() => _farmId = f.id),
          ),
        if (report != null)
          ..._weather(context, farm, report)
        else if (farm?.place == null && weather.needsPlace)
          ChoosePlace(key: ValueKey<String?>(farm?.id), farm: farm)
        else if (weather.statusAt(farm?.place) == LoadStatus.failed)
          AppErrorState(onRetry: context.read<WeatherCubit>().load)
        else
          const AppSkeleton(height: 240, radius: 28),
      ],
    );
  }

  /// The farm, and the full name of the village when the farm lies there.
  static String _subtitle(BuildContext context, Farm? farm, WeatherReport report) {
    final String code = context.watch<AccountCubit>().state?.placeCode ?? '';
    final PlaceBook? book = context.watch<PlacesCubit>().state;
    final String? home = book?.fullName(context, code);
    final MapPoint? place = farm?.place;
    final bool nearHome = place == null || (book?.isInside(place, code) ?? false);
    return <String>[
      if (place != null) farm!.title(context),
      if (nearHome) home ?? context.tr('Your place'),
      context.updatedWords(report),
    ].join('. ');
  }

  List<Widget> _weather(BuildContext context, Farm? farm, WeatherReport report) {
    final DateTime now = AppClock.cambodia();
    final bool old = report.isOld(now);
    final List<WeatherHint> hints = WeatherAdvice.hints(report, now);
    final List<DayForecast> days = <DayForecast>[
      for (int i = old ? 0 : 1; i <= WeatherAdvice.sureDays; i++)
        ?report.dayOf(WeatherReport.dayAfter(now, i)),
    ];
    return <Widget>[
      if (old) OldForecast(farm: farm),
      if (hints.isNotEmpty) ...<Widget>[HintCard(hints: hints), const CallCard()],
      if (farm != null && farm.place == null) _NoPlaceYet(farm: farm),
      _Part(
        title: context.tr('Can I work today?'),
        child: old
            ? WorkRows(advice: WeatherAdvice.forDay(report, now, now))
            : WorkRows(advice: context.adviceFor(report, now, farm)),
      ),
      if (!old) ...<Widget>[
        _Part(
          title: context.tr('Next 24 hours'),
          text: context.tr('Chance of rain, and wind in km/h'),
          child: HourStrip(report: report),
        ),
      ],
      if (days.isNotEmpty)
        _Part(
          title: context.tr(old ? 'The saved days' : 'Next 7 days'),
          text: old ? context.tr('These days may have changed') : null,
          child: DayRows(days: days, farm: farm),
        ),
      if (!old) MoreNumbers(report: report),
      if (hints.isEmpty) const CallCard(),
      const _TellMe(),
      const WeatherCredit(),
    ];
  }
}

class _Part extends StatelessWidget {
  const _Part({required this.title, required this.child, this.text});

  final String title;
  final String? text;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
      if (text != null) Text(text!, style: context.text.bodyMedium),
      const Gap.xs(),
      child,
    ],
  );
}

/// Each farm has weather of its own.
class _FarmChooser extends StatelessWidget {
  const _FarmChooser({required this.farms, required this.chosen, required this.onChosen});

  final List<Farm> farms;
  final Farm chosen;
  final ValueChanged<Farm> onChosen;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      spacing: AppSpacing.xs,
      children: <Widget>[
        for (final Farm f in farms)
          Semantics(
            button: true,
            selected: f.id == chosen.id,
            child: Material(
              color: f.id == chosen.id ? context.scheme.primary : context.scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: context.shape.small,
                side: BorderSide(color: context.scheme.primary, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChosen(f),
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppSpacing.touch, maxWidth: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    spacing: 6,
                    children: <Widget>[
                      if (f.id == chosen.id)
                        Icon(AppIcons.check, size: AppIcons.sm, color: context.scheme.onPrimary),
                      Flexible(
                        child: Text(
                          f.title(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium!.copyWith(
                            color: f.id == chosen.id
                                ? context.scheme.onPrimary
                                : context.colors.heading,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Shown above the weather of the village, until the farm has a place.
class _NoPlaceYet extends StatelessWidget {
  const _NoPlaceYet({required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: <Widget>[
      NoteBox(
        quiet: true,
        title: context.tr('Where is this farm?'),
        text: context.tr('This is the weather near you. Tell us where the farm is.'),
      ),
      AppButton.outlined(
        label: context.tr('Set the place'),
        icon: AppIcons.place,
        expand: true,
        onPressed: () => context.open(AppRoute.weatherPlace, arguments: farm.id),
      ),
    ],
  );
}

/// Leads to the reminders while the phone may not show any.
class _TellMe extends StatefulWidget {
  const _TellMe();

  @override
  State<_TellMe> createState() => _TellMeState();
}

class _TellMeState extends State<_TellMe> {
  bool _allowed = true;

  @override
  void initState() {
    super.initState();
    _look();
  }

  Future<void> _look() async {
    bool allowed = true;
    try {
      allowed = await locator<NoticeSender>().isAllowed();
    } on Object {
      // A phone without notifications needs no button for them.
    }
    if (mounted) {
      setState(() => _allowed = allowed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool wanted = context.watch<SettingsCubit>().state.reminders.contains(
      ReminderKind.weather,
    );
    return _allowed && wanted
        ? const SizedBox()
        : AppButton.outlined(
            label: context.tr('Tell me before bad weather'),
            icon: AppIcons.notifications,
            expand: true,
            onPressed: () async {
              await context.open(AppRoute.reminders);
              await _look();
            },
          );
  }
}
