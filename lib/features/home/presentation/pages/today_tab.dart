import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/farms_picture.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/job_list.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/weather_strip.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The first page of every day: farms, weather and the jobs that are left.
class TodayTab extends StatelessWidget {
  const TodayTab({required this.onOpenWeather, super.key});

  final VoidCallback onOpenWeather;

  @override
  Widget build(BuildContext context) {
    final FarmsState farms = context.watch<FarmsCubit>().state;
    final bool isFirstDay = farms.status == LoadStatus.ready && farms.farms.isEmpty;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppPage.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Greeting(isFirstDay: isFirstDay),
              Expanded(
                child: SingleChildScrollView(
                  child: isFirstDay
                      ? const _FirstDay()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            FarmsPicture(farms: farms.farms),
                            WeatherStrip(onTap: onOpenWeather),
                            const JobList(),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: isFirstDay
                    ? AppButton(
                        label: context.tr('Add your first farm'),
                        icon: AppIcons.add,
                        size: AppButtonSize.large,
                        expand: true,
                        onPressed: () => context.open(AppRoute.land),
                      )
                    : const _RecordBar(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.isFirstDay});

  final bool isFirstDay;

  @override
  Widget build(BuildContext context) {
    final Account? account = context.watch<AccountCubit>().state;
    final String name = account?.name ?? '';
    final String hello = isFirstDay ? 'Welcome' : 'Hello';
    return PageTitle(
      title: name.isEmpty
          ? context.tr(hello)
          : context.tr('$hello, {name}', <String, Object>{'name': name}),
      subtitle: context.longDate(AppClock.now()),
      trailing: Row(
        spacing: 10,
        children: <Widget>[
          IconButton(
            tooltip: context.tr("Listen to today's page"),
            onPressed: () =>
                AppToast.show(context, context.tr('Reading aloud comes in the next step')),
            style: IconButton.styleFrom(
              backgroundColor: context.colors.quiet,
              foregroundColor: context.colors.heading,
              fixedSize: const Size.square(AppSpacing.touch),
            ),
            icon: const Icon(AppIcons.listen),
          ),
          Tooltip(
            message: context.tr('Your profile'),
            child: InkWell(
              borderRadius: context.shape.small,
              onTap: () => context.open(AppRoute.profile),
              child: AppAvatar(name: name.isEmpty ? '?' : name, size: 48),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordBar extends StatelessWidget {
  const _RecordBar();

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: <Widget>[
      Expanded(
        child: AppButton(
          label: context.tr('Record work'),
          icon: AppIcons.add,
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => context.open(AppRoute.record),
        ),
      ),
      IconButton(
        tooltip: context.tr('Record by speaking'),
        onPressed: () => context.open(AppRoute.speak),
        iconSize: 30,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(60),
          backgroundColor: context.colors.accent,
          foregroundColor: context.colors.onAccent,
        ),
        icon: const Icon(AppIcons.microphone),
      ),
    ],
  );
}

class _FirstDay extends StatelessWidget {
  const _FirstDay();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const EmptyLandPicture(),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: <Widget>[
            Text(context.tr('Your land is still empty'), style: context.text.titleLarge),
            Text(
              context.tr(
                'Add one farm. Then this page shows its jobs for today and tells you when it needs water.',
              ),
              style: context.text.bodyLarge,
            ),
          ],
        ),
      ),
    ],
  );
}
