import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/home/presentation/widgets/farms_picture.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The farm that needs the farmer most, on top of the drawn land. Without
/// [task] it says that all farms are fine.
class ImportantFarm extends StatelessWidget {
  const ImportantFarm({required this.task, super.key});

  final FarmTask? task;

  @override
  Widget build(BuildContext context) => Stack(
    children: <Widget>[
      const Positioned.fill(child: LandPicture(asset: 'assets/images/home_map.webp')),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
        child: Material(
          color: context.scheme.surface,
          borderRadius: context.shape.card,
          clipBehavior: Clip.antiAlias,
          child: task == null ? const _AllGood() : _Task(task: task!),
        ),
      ),
    ],
  );
}

class _Task extends StatelessWidget {
  const _Task({required this.task});

  final FarmTask task;

  @override
  Widget build(BuildContext context) {
    final Color tone = context.tone(AppTone.warning).solid;
    return InkWell(
      onTap: () => context.open(AppRoute.farm, arguments: task.farm.id),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: <Widget>[
            Row(
              spacing: 14,
              children: <Widget>[
                AppPicture(task.farm.crop.picture, size: 64, ground: false),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(context.tr('Needs you most'), style: context.text.bodyMedium),
                      Text(task.farm.title(context), style: context.text.titleLarge),
                      Text(
                        context.tr(task.need.status),
                        style: context.text.titleSmall!.copyWith(color: tone),
                      ),
                    ],
                  ),
                ),
                Icon(AppIcons.chevron, color: context.colors.heading),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(context.tr(task.job), style: context.text.titleMedium),
                Text(context.tr(task.reason, task.values), style: context.text.bodyMedium),
              ],
            ),
            AppButton(
              label: context.tr('I did it'),
              icon: AppIcons.check,
              expand: true,
              onPressed: () => context.recordTask(task),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllGood extends StatelessWidget {
  const _AllGood();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      spacing: 14,
      children: <Widget>[
        const LeafCheck(checked: true),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(context.tr('Nothing to do today'), style: context.text.titleLarge),
              Text(
                context.tr('Write down what you do on your farms, so this page stays right.'),
                style: context.text.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
