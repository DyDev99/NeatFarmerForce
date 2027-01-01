import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/domain/job_tick.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/record_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What else the farms need, and what the farmer wrote down today.
class TodayList extends StatelessWidget {
  const TodayList({
    required this.tasks,
    required this.done,
    required this.ticked,
    required this.onTick,
    required this.onUntick,
    super.key,
  });

  final List<FarmTask> tasks;
  final List<(WorkRecord, Farm)> done;

  /// Done today, without a record.
  final List<(JobTick, Farm)> ticked;
  final ValueChanged<FarmTask> onTick;
  final ValueChanged<JobTick> onUntick;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (tasks.isNotEmpty) _heading(context, 'Also today'),
        for (final FarmTask task in tasks)
          _Line(
            title: context.tr(task.job),
            farm: task.farm.title(context),
            note: context.tr(task.reason, task.values),
            done: false,
            onTap: () => context.recordTask(task),
            onCheck: () => onTick(task),
          ),
        if (tasks.isNotEmpty && (done.isNotEmpty || ticked.isNotEmpty)) const Gap.md(),
        if (done.isNotEmpty || ticked.isNotEmpty) _heading(context, 'Done today'),
        for (final (JobTick job, Farm farm) in ticked)
          _Line(
            title: context.tr(job.need.job),
            farm: farm.title(context),
            done: true,
            onTap: () => context.open(AppRoute.farm, arguments: farm.id),
            onCheck: () => onUntick(job),
          ),
        for (final (WorkRecord record, Farm farm) in done)
          _Line(
            title: record.words(context),
            farm: farm.title(context),
            done: true,
            onTap: () => context.open(AppRoute.farm, arguments: farm.id),
          ),
      ],
    ),
  );

  Widget _heading(BuildContext context, String text) =>
      Semantics(header: true, child: Text(context.tr(text), style: context.text.titleLarge));
}

class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    required this.farm,
    required this.done,
    required this.onTap,
    this.note,
    this.onCheck,
  });

  final String title;
  final String farm;
  final String? note;
  final bool done;
  final VoidCallback onTap;

  /// Ticks the job, or takes the tick away. Null for a written record.
  final VoidCallback? onCheck;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: done,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.colors.border)),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          spacing: 14,
          children: <Widget>[
            if (onCheck == null)
              LeafCheck(checked: done)
            else
              IconButton(
                onPressed: onCheck,
                tooltip: context.tr(done ? 'Not done yet' : 'Done'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.touch,
                  height: AppSpacing.touch,
                ),
                icon: LeafCheck(checked: done),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: context.text.titleMedium!.copyWith(
                      color: done ? context.colors.textMuted : null,
                    ),
                  ),
                  Text(farm, style: context.text.bodyMedium),
                  if (note != null) Text(note!, style: context.text.bodySmall),
                ],
              ),
            ),
            Icon(AppIcons.chevron, color: context.colors.heading),
          ],
        ),
      ),
    ),
  );
}
