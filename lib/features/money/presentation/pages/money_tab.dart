import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/money/presentation/money_colors.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class MoneyTab extends StatelessWidget {
  const MoneyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Farm> farms = context.watch<FarmsCubit>().state.farms;
    final SeasonReport report = SeasonReport.fromRecords(
      context.watch<DiaryCubit>().state.records,
      farms,
    );
    final int biggest = report.farms.fold<int>(1, (int top, FarmMoney f) {
      final int here = f.spent > f.earned ? f.spent : f.earned;
      return here > top ? here : top;
    });
    return AppPage(
      title: context.tr('Money'),
      subtitle: context.tr('This season, in riel'),
      showBack: false,
      footer: <Widget>[
        AppButton(
          label: context.tr('Add a cost or a sale'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => context.open(AppRoute.record),
        ),
      ],
      children: <Widget>[
        Row(
          spacing: AppSpacing.sm,
          children: <Widget>[
            Expanded(
              child: _Total(label: 'Spent', value: report.spent, strong: false),
            ),
            Expanded(
              child: _Total(label: 'Earned', value: report.earned, strong: true),
            ),
          ],
        ),
        const Gap(14),
        Text(context.tr(_summary(report)), style: context.text.bodyLarge),
        const Gap.sm(),
        SectionHeader(
          title: context.tr('Farm by farm'),
          actionLabel: context.tr('Analysis'),
          onAction: () => context.open(AppRoute.analysis),
        ),
        for (final (int i, Farm farm) in farms.indexed)
          _FarmMoneyRow(farm: farm, money: report.farms[i], biggest: biggest),
      ],
    );
  }

  static String _summary(SeasonReport r) => r.spent == 0 && r.earned == 0
      ? 'Nothing yet. Your first cost or sale will stand here.'
      : r.kept >= 0
      ? 'You earned more than you spent so far.'
      : 'Your rice and corn are not sold yet. Bananas have already paid for themselves.';
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.strong});

  final String label;
  final int value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final ToneColors straw = context.tone(AppTone.warning);
    final Color ink = strong ? context.scheme.onPrimary : straw.onSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: strong ? context.scheme.primary : straw.soft,
        borderRadius: context.shape.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(context.tr(label), style: context.text.bodyMedium!.copyWith(color: ink)),
          FittedBox(
            child: Text(
              AppFormat.riel(value),
              style: context.text.headlineMedium!.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _FarmMoneyRow extends StatelessWidget {
  const _FarmMoneyRow({required this.farm, required this.money, required this.biggest});

  final Farm farm;
  final FarmMoney money;
  final int biggest;

  String? _harvest(BuildContext context) {
    final int? day = farm.dayOf(AppClock.now());
    final int? all = farm.crop.daysToHarvest;
    return day == null || all == null || day >= all || money.earned > 0
        ? null
        : context.tr('Harvest in about {n} days', <String, Object>{'n': all - day});
  }

  @override
  Widget build(BuildContext context) {
    final String? harvest = _harvest(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: <Widget>[
          Text(farm.title(context), style: context.text.titleMedium),
          _bar(context, 'Spent', money.spent, context.spentColor),
          if (money.earned > 0) _bar(context, 'Earned', money.earned, context.earnedColor),
          if (harvest != null) Text(harvest, style: context.text.bodyMedium),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, String label, int value, Color color) => Row(
    spacing: 10,
    children: <Widget>[
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: (value / biggest).clamp(.01, 1),
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        width: 148,
        child: Text(
          '${AppFormat.riel(value)} ${context.tr(label).toLowerCase()}',
          style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
        ),
      ),
    ],
  );
}
