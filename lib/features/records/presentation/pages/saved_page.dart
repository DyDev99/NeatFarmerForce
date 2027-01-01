import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    hero: const PlantPanel(picture: 'assets/images/stage_rice_2.webp'),
    footer: <Widget>[
      AppButton(
        label: context.tr('Done'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: context.backToHome,
      ),
      AppButton.secondary(
        label: context.tr('Record more'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => context.openInstead(AppRoute.record),
      ),
    ],
    children: <Widget>[
      const Gap.lg(),
      Row(
        spacing: AppSpacing.sm,
        children: <Widget>[
          Flexible(child: Text(context.tr('Saved'), style: context.text.displaySmall)),
          const LeafCheck(checked: true),
        ],
      ),
      const Gap.xs(),
      Text(
        context.tr('It is in your farm diary.'),
        style: context.text.bodyLarge!.copyWith(fontSize: 20),
      ),
      const Gap(20),
      if (!context.watch<SyncCubit>().state.online)
        NoteBox(
          title: context.tr('No signal here, and that is fine'),
          text: context.tr(
            context.watch<SyncCubit>().state.hasAccount
                ? 'It is kept on your phone and sent later by itself.'
                : 'It is kept on your phone.',
          ),
        ),
    ],
  );
}
