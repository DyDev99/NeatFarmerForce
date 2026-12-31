import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/money/presentation/money_colors.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class CostsPage extends StatefulWidget {
  const CostsPage({super.key});

  @override
  State<CostsPage> createState() => _CostsPageState();
}

class _CostsPageState extends State<CostsPage> {
  /// Null shows all farms together.
  String? _farmId;

  @override
  Widget build(BuildContext context) {
    final FarmsState farms = context.watch<FarmsCubit>().state;
    final DiaryState diary = context.watch<DiaryCubit>().state;
    final List<(CostGroup, int)> costs = costsByGroup(
      _farmId == null ? diary.records : diary.ofFarm(_farmId!),
    );
    final int total = costs.fold<int>(0, (int sum, (CostGroup, int) c) => sum + c.$2);
    final Farm? farm = farms.byId(_farmId);
    return AppPage(
      title: context.tr('Where the money goes'),
      subtitle: context.tr('This season, in riel'),
      footer: <Widget>[
        AppButton(
          label: context.tr('Add a cost'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => context.open(AppRoute.record, arguments: _farmId),
        ),
      ],
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            AppChoiceChip(
              label: context.tr('All'),
              selected: _farmId == null,
              onSelected: (_) => setState(() => _farmId = null),
            ),
            for (final Farm f in farms.farms)
              AppChoiceChip(
                label: context.tr(f.crop.label),
                selected: f.id == _farmId,
                onSelected: (_) => setState(() => _farmId = f.id),
              ),
          ],
        ),
        const Gap.md(),
        Text(
          context.tr('{farm}, spent so far', <String, Object>{
            'farm': farm?.title(context) ?? context.tr('All farms'),
          }),
          style: context.text.bodyMedium,
        ),
        Text(AppFormat.riel(total), style: context.text.displaySmall),
        const Gap.sm(),
        for (final (CostGroup group, int value) in costs)
          ValueBar(
            label: context.tr(group.label),
            value: AppFormat.riel(value),
            fraction: value / costs.first.$2,
            color: context.spentColor,
          ),
        const Gap.md(),
        if (costs.isEmpty)
          NoteBox(quiet: true, text: context.tr('No costs yet.'))
        else
          NoteBox(
            title: context.tr('{group} is your biggest cost', <String, Object>{
              'group': context.tr(costs.first.$1.label),
            }),
            text: context.tr('It is {percent}% of what you spent.', <String, Object>{
              'percent': (costs.first.$2 / total * 100).round(),
            }),
          ),
      ],
    );
  }
}
