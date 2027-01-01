import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/home/presentation/cubit/jobs_cubit.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/farms_picture.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/important_farm.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/today_list.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/weather_strip.dart';
import 'package:nff_farmer_app/features/photos/presentation/widgets/my_avatar.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/features/records/presentation/open_speaking.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The first page of every day: the farm that needs the farmer most, the
/// weather, and what else there is to do.
class TodayTab extends StatefulWidget {
  const TodayTab({required this.onOpenWeather, super.key});

  final VoidCallback onOpenWeather;

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // It may be another day when the farmer comes back to the app.
    _life = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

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
                      : _Day(farms: farms, onOpenWeather: widget.onOpenWeather),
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

class _Day extends StatelessWidget {
  const _Day({required this.farms, required this.onOpenWeather});

  final FarmsState farms;
  final VoidCallback onOpenWeather;

  @override
  Widget build(BuildContext context) {
    final DiaryState diary = context.watch<DiaryCubit>().state;
    if (farms.status == LoadStatus.failed || diary.status == LoadStatus.failed) {
      return AppErrorState(
        onRetry: () {
          context.read<FarmsCubit>().start();
          context.read<DiaryCubit>().start();
        },
      );
    }
    // Without the diary every farm would look forgotten.
    if (farms.status != LoadStatus.ready || diary.status != LoadStatus.ready) {
      return const Padding(padding: EdgeInsets.all(20), child: AppSkeletonList(rows: 3));
    }
    final DateTime now = AppClock.now();
    final List<FarmTask> tasks = FarmCare.tasksOf(farms.farms.map(context.careOf));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ImportantFarm(task: tasks.firstOrNull),
        WeatherStrip(onTap: onOpenWeather),
        TodayList(
          tasks: tasks.skip(1).toList(),
          ticked: <(JobTick, Farm)>[
            for (final JobTick t in context.watch<JobsCubit>().state)
              if (t.day.dayOnly == now.dayOnly)
                if (farms.byId(t.farmId) case final Farm farm) (t, farm),
          ],
          onTick: context.read<JobsCubit>().tick,
          onUntick: context.read<JobsCubit>().untick,
          done: <(WorkRecord, Farm)>[
            for (final WorkRecord r in diary.records)
              if (r.at.dayOnly == now.dayOnly)
                if (farms.byId(r.farmId) case final Farm farm) (r, farm),
          ],
        ),
      ],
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
      trailing: Tooltip(
        message: context.tr('Your profile'),
        child: InkWell(
          borderRadius: context.shape.small,
          onTap: () => context.open(AppRoute.profile),
          child: account == null
              ? const AppAvatar(name: '?', size: 48)
              : MyAvatar(name: name.isEmpty ? '?' : name, size: 48),
        ),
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
        onPressed: () => openSpeaking(context),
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
