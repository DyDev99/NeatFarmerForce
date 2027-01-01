import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/domain/farm_care.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_care_words.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class FarmsTab extends StatelessWidget {
  const FarmsTab({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<FarmsCubit, FarmsState>(
    builder: (BuildContext context, FarmsState state) => AppPage(
      title: context.tr('Your farms'),
      subtitle: farmsSummary(context, state),
      showBack: false,
      bodyGap: AppSpacing.sm,
      trailing: state.farms.isEmpty
          ? null
          : PillButton(
              icon: AppIcons.map,
              label: context.tr('Map'),
              quiet: true,
              onPressed: () => context.open(AppRoute.allFarmsMap),
            ),
      children: <Widget>[
        if (state.status.isBusy && state.farms.isEmpty)
          const AppSkeletonList(rows: 3)
        else if (state.status == LoadStatus.failed)
          AppErrorState(onRetry: context.read<FarmsCubit>().start)
        else ...<Widget>[
          for (final Farm farm in state.farms) FarmCard(farm: farm),
          const AddFarmButton(),
          const _SickLeafButton(),
        ],
      ],
    ),
  );
}

/// `3 farms, 1.6 hectares`
String farmsSummary(BuildContext context, FarmsState state) => context.tr(
  '{n} farms, {size} hectares',
  <String, Object>{'n': state.farms.length, 'size': AppFormat.hectares(state.hectares)},
);

class FarmCard extends StatelessWidget {
  const FarmCard({required this.farm, super.key});

  final Farm farm;

  @override
  Widget build(BuildContext context) => _card(context, context.careOf(farm));

  Widget _card(BuildContext context, FarmCare care) => Material(
    color: context.colors.surfaceMuted,
    borderRadius: context.shape.card,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.open(AppRoute.farm, arguments: farm.id),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          spacing: 14,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppLook.light.palette.selected,
                borderRadius: context.shape.control,
              ),
              child: AppPicture(farm.crop.picture, size: 76, ground: false),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(farm.title(context), style: context.text.titleLarge),
                  Text(care.farm.line(context), style: context.text.bodyMedium),
                  Text(context.tr(farm.land.label), style: context.text.bodyMedium),
                  const Gap.xxs(),
                  Text(
                    context.tr(care.status),
                    style: context.text.titleSmall!.copyWith(color: context.tone(care.tone).solid),
                  ),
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

class AddFarmButton extends StatelessWidget {
  const AddFarmButton({super.key});

  @override
  Widget build(BuildContext context) => DashedButton(
    label: context.tr('Add a farm'),
    icon: AppIcons.add,
    onPressed: () => context.open(AppRoute.land),
  );
}

class _SickLeafButton extends StatelessWidget {
  const _SickLeafButton();

  @override
  Widget build(BuildContext context) => Material(
    color: context.scheme.primary,
    borderRadius: context.shape.card,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.open(AppRoute.checkLeaf),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          spacing: 14,
          children: <Widget>[
            Icon(AppIcons.camera, size: 34, color: context.scheme.onPrimary),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr('A leaf looks sick?'),
                    style: context.text.titleMedium!.copyWith(color: context.scheme.onPrimary),
                  ),
                  Text(
                    context.tr('Compare it with pictures'),
                    style: context.text.bodyMedium!.copyWith(color: context.scheme.onPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
