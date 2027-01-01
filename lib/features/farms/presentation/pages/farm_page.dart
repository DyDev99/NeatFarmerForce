import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/crop.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/widgets/farm_map_preview.dart';
import 'package:nff_farmer_app/features/photos/presentation/widgets/record_photos.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/features/records/presentation/record_words.dart';
import 'package:nff_farmer_app/features/weather/presentation/widgets/farm_weather.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// One farm: map, the job of today, how far it has grown, and its diary.
class FarmPage extends StatelessWidget {
  const FarmPage({required this.farmId, super.key});

  final String farmId;

  @override
  Widget build(BuildContext context) {
    final Farm? farm = context.select((FarmsCubit c) => c.state.byId(farmId));
    if (farm == null) {
      return AppPage(
        title: context.tr('Your farms'),
        children: <Widget>[AppLoadingState(message: context.tr('Loading'))],
      );
    }
    final List<WorkRecord> diary = context.select((DiaryCubit c) => c.state).ofFarm(farmId);
    final FarmCare care = context.careOf(farm);
    return AppPage(
      hero: FarmMapPreview(farm: farm),
      footer: <Widget>[
        AppButton(
          label: context.tr('Record work here'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => context.open(AppRoute.record, arguments: farm.id),
        ),
      ],
      children: <Widget>[
        const Gap.sm(),
        Text(farm.title(context), style: context.text.headlineMedium),
        Text(
          <String>[
            if (farm.plants == null) context.tr(farm.crop.label) else farm.line(context),
            farm.size(context),
            context.tr(farm.land.label),
          ].join(', '),
          style: context.text.bodyMedium,
        ),
        const Gap(14),
        _CareBox(care: care),
        const Gap(18),
        FarmWeather(place: farm.place),
        _Growth(farm: care.farm),
        const Gap(18),
        Text(context.tr('What you did'), style: context.text.titleLarge),
        const Gap.xs(),
        if (diary.isEmpty)
          Text(
            context.tr('Nothing yet. Your first work will stand here.'),
            style: context.text.bodyMedium,
          ),
        _Diary(records: diary),
      ],
    );
  }
}

/// What this farm needs today. Without a need it says so.
class _CareBox extends StatelessWidget {
  const _CareBox({required this.care});

  final FarmCare care;

  @override
  Widget build(BuildContext context) {
    if (care.waitsForPlanting) {
      return NoteBox(
        title: context.tr(care.status),
        text: context.tr('Write it down when you plant'),
        trailing: AppButton(
          label: context.tr('I did it'),
          onPressed: () => context.open(
            AppRoute.recordDetails,
            arguments: (kind: WorkKind.plant, farmId: care.farm.id),
          ),
        ),
      );
    }
    if (care.isGood) {
      return NoteBox(
        quiet: true,
        title: context.tr(care.status),
        text: context.tr(
          care.status == FarmCare.rainComing
              ? 'Wait with water and fertilizer'
              : 'Nothing to do today',
        ),
      );
    }
    return Column(
      spacing: AppSpacing.xs,
      children: <Widget>[
        for (final FarmTask task in care.tasks)
          NoteBox(
            title: context.tr(task.job),
            text: context.tr(task.reason, task.values),
            trailing: AppButton(
              label: context.tr('I did it'),
              onPressed: () => context.recordTask(task),
            ),
          ),
      ],
    );
  }
}

class _Growth extends StatelessWidget {
  const _Growth({required this.farm});

  final Farm farm;

  static const Map<Crop, List<String>> _names = <Crop, List<String>>{
    Crop.rice: <String>['Sprout', 'Young', 'Full leaf', 'Harvest'],
    Crop.corn: <String>['Sprout', 'Knee high', 'Flower', 'Cobs'],
    Crop.banana: <String>['Shoot', 'Big leaves', 'Flower', 'Fruit'],
  };

  String _title(BuildContext context) {
    final int? day = farm.dayOf(AppClock.now());
    final int? all = farm.crop.daysToHarvest;
    if (farm.plants != null) {
      return context.tr('{n} of {all} plants have fruit', <String, Object>{
        'n': farm.plantsWithFruit ?? 0,
        'all': farm.plants!,
      });
    }
    if (day == null) {
      return context.tr('Not planted yet');
    }
    return all == null
        ? context.tr('Day {n}', <String, Object>{'n': day})
        : context.tr('Day {n} of about {all}', <String, Object>{'n': day, 'all': all});
  }

  @override
  Widget build(BuildContext context) {
    final List<String>? names = _names[farm.crop];
    final int now = farm.stageOn(AppClock.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: <Widget>[
        Text(_title(context), style: context.text.titleLarge),
        if (names != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: <Widget>[
              for (final (int i, String name) in names.indexed)
                Expanded(
                  child: _Stage(crop: farm.crop, index: i, name: name, isNow: i == now),
                ),
            ],
          ),
      ],
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({required this.crop, required this.index, required this.name, required this.isNow});

  final Crop crop;
  final int index;
  final String name;
  final bool isNow;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isNow,
    child: Column(
      spacing: AppSpacing.xxs,
      children: <Widget>[
        Container(
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isNow ? context.scheme.primaryContainer : context.colors.surfaceMuted,
            borderRadius: context.shape.control,
            border: isNow ? Border.all(color: context.scheme.primary, width: 2) : null,
          ),
          child: crop == Crop.rice
              ? Image.asset(
                  'assets/images/stage_rice_$index.webp',
                  height: 76,
                  excludeFromSemantics: true,
                )
              : AppPicture(
                  'assets/pictures/stage_${crop.name}_$index.svg',
                  size: 74,
                  ground: false,
                ),
        ),
        Text(
          context.tr(name),
          textAlign: TextAlign.center,
          style: context.text.bodySmall!.copyWith(
            color: isNow ? context.colors.heading : null,
            fontWeight: isNow ? AppFontWeight.semibold : null,
          ),
        ),
      ],
    ),
  );
}

/// The newest work first. Older work comes in pages, so a long diary opens
/// as fast as a short one.
class _Diary extends StatefulWidget {
  const _Diary({required this.records});

  final List<WorkRecord> records;

  @override
  State<_Diary> createState() => _DiaryState();
}

class _DiaryState extends State<_Diary> {
  static const int _page = 20;
  int _shown = 3;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      for (final WorkRecord record in widget.records.take(_shown)) _DiaryLine(record: record),
      if (widget.records.length > _shown)
        AppButton.text(
          label: context.tr('Show older work'),
          expand: true,
          onPressed: () => setState(() => _shown += _page),
        ),
    ],
  );
}

class _DiaryLine extends StatelessWidget {
  const _DiaryLine({required this.record});

  final WorkRecord record;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(record.words(context), style: context.text.titleMedium)),
            Text(context.dayAndMonth(record.at), style: context.text.bodyMedium),
          ],
        ),
        RecordPhotos(recordId: record.id),
      ],
    ),
  );
}
