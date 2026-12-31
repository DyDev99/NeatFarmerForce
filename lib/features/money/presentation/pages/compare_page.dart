import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/money/presentation/cubit/last_season_cubit.dart';
import 'package:nff_farmer_app/features/money/presentation/money_colors.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Which farm gave the most, in total and for its size.
class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  bool _byHectare = false;

  int _value(FarmMoney f) => _byHectare ? f.keptPerHectare : f.kept;

  @override
  Widget build(BuildContext context) {
    final SeasonReport? report = context.watch<LastSeasonCubit>().state;
    if (report == null) {
      return AppPage(
        title: context.tr('Compare farms'),
        children: <Widget>[
          AppEmptyState(
            icon: AppIcons.chart,
            title: context.tr('No finished season yet'),
            message: context.tr('After your first harvest you can compare your farms here.'),
          ),
        ],
      );
    }
    final List<FarmMoney> farms = <FarmMoney>[...report.farms]
      ..sort((FarmMoney a, FarmMoney b) => _value(b).compareTo(_value(a)));
    final String best = context.tr(farms.first.crop);
    return AppPage(
      title: context.tr('Compare farms'),
      subtitle: context.tr('Last season, in riel'),
      footer: <Widget>[
        AppButton.secondary(
          label: context.tr('Share this report'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => context.open(AppRoute.people),
        ),
      ],
      children: <Widget>[
        AppSegmented<bool>(
          value: _byHectare,
          onChanged: (bool v) => setState(() => _byHectare = v),
          options: <AppOption<bool>>[
            AppOption<bool>(value: false, label: context.tr('In total')),
            AppOption<bool>(value: true, label: context.tr('For each hectare')),
          ],
        ),
        const Gap.md(),
        Text(
          context.tr(
            _byHectare ? 'For their size, {crop} gave the most' : '{crop} gave you the most money',
            <String, Object>{'crop': _byHectare ? best.toLowerCase() : best},
          ),
          style: context.text.titleLarge,
        ),
        Text(
          context.tr(
            _byHectare
                ? 'What you kept for each hectare, after costs.'
                : 'What you kept from each farm, after costs.',
          ),
          style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
        ),
        const Gap.sm(),
        for (final FarmMoney f in farms)
          ValueBar(
            label: context.tr(f.crop),
            value: AppFormat.riel(_value(f)),
            fraction: _value(farms.first) <= 0 ? 0 : _value(f) / _value(farms.first),
            color: context.earnedColor,
          ),
        const Gap(20),
        Text(context.tr('All the numbers'), style: context.text.titleLarge),
        const Gap.xs(),
        _Numbers(farms: report.farms),
      ],
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers({required this.farms});

  final List<FarmMoney> farms;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, TextStyle? style, {bool first = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: first ? Alignment.centerLeft : Alignment.centerRight,
        child: Text(text, style: style),
      ),
    );
    final TextStyle ink = context.text.bodyMedium!.copyWith(color: context.scheme.onSurface);
    return Table(
      columnWidths: const <int, TableColumnWidth>{0: FlexColumnWidth(1.1)},
      border: TableBorder(horizontalInside: BorderSide(color: context.colors.border)),
      children: <TableRow>[
        TableRow(
          children: <Widget>[
            for (final (int i, String t) in const <String>[
              'Farm',
              'Spent',
              'Earned',
              'Kept',
            ].indexed)
              cell(context.tr(t), context.text.bodyMedium, first: i == 0),
          ],
        ),
        for (final FarmMoney f in farms)
          TableRow(
            children: <Widget>[
              cell(context.tr(f.crop), context.text.titleSmall, first: true),
              cell(AppFormat.riel(f.spent), ink),
              cell(AppFormat.riel(f.earned), ink),
              cell(AppFormat.riel(f.kept), context.text.titleSmall),
            ],
          ),
      ],
    );
  }
}
