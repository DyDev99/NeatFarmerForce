import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/money/domain/season_report.dart';
import 'package:nff_farmer_app/features/money/presentation/cubit/last_season_cubit.dart';
import 'package:nff_farmer_app/features/money/presentation/money_colors.dart';
import 'package:nff_farmer_app/features/money/presentation/widgets/month_chart.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  bool _last = false;

  @override
  Widget build(BuildContext context) {
    final SeasonReport? lastSeason = context.watch<LastSeasonCubit>().state;
    final SeasonReport now = SeasonReport.fromRecords(
      context.watch<DiaryCubit>().state.records,
      context.watch<FarmsCubit>().state.farms,
    );
    final SeasonReport report = _last && lastSeason != null ? lastSeason : now;
    return AppPage(
      title: context.tr('Season analysis'),
      subtitle: context.tr('All farms, in riel'),
      footer: <Widget>[
        Row(
          spacing: AppSpacing.sm,
          children: <Widget>[
            Expanded(
              child: AppButton.secondary(
                label: context.tr('Costs'),
                expand: true,
                onPressed: () => context.open(AppRoute.costs),
              ),
            ),
            Expanded(
              child: AppButton(
                label: context.tr('Compare farms'),
                expand: true,
                onPressed: () => context.open(AppRoute.compare),
              ),
            ),
          ],
        ),
      ],
      children: <Widget>[
        if (lastSeason != null)
          AppSegmented<bool>(
            value: _last,
            onChanged: (bool v) => setState(() => _last = v),
            options: <AppOption<bool>>[
              AppOption<bool>(value: false, label: context.tr('This season')),
              AppOption<bool>(value: true, label: context.tr('Last season')),
            ],
          ),
        const Gap.md(),
        if (report.months.isEmpty)
          AppEmptyState(
            icon: AppIcons.chart,
            title: context.tr('Nothing to count yet'),
            message: context.tr('Record a cost or a sale. It appears here at once.'),
          )
        else
          _Report(key: ValueKey<bool>(_last), report: report),
      ],
    );
  }
}

class _Report extends StatefulWidget {
  const _Report({required this.report, super.key});

  final SeasonReport report;

  @override
  State<_Report> createState() => _ReportState();
}

class _ReportState extends State<_Report> {
  late int _month = widget.report.months.length - 1;

  (String, String) _words(BuildContext context) {
    final SeasonReport r = widget.report;
    if (r.isFinished) {
      return (
        context.tr('You kept {n} riel', <String, Object>{'n': AppFormat.riel(r.kept)}),
        context.tr('Most of it came in October, when you sold the rice and the corn.'),
      );
    }
    return r.kept < 0
        ? (
            context.tr('You have spent more than you earned so far'),
            context.tr('That is normal before harvest. Your rice and corn are still in the field.'),
          )
        : (
            context.tr('You have earned more than you spent so far'),
            context.tr('Write down every cost, so this number stays right.'),
          );
  }

  @override
  Widget build(BuildContext context) {
    final SeasonReport r = widget.report;
    final (String title, String note) = _words(context);
    final MonthMoney month = r.months[_month.clamp(0, r.months.length - 1)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(title, style: context.text.titleLarge),
        Text(note, style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface)),
        const Gap.sm(),
        const Divider(),
        const Gap.sm(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _Sum(label: 'Spent', value: r.spent, color: context.spentColor),
            ),
            Expanded(
              child: _Sum(label: 'Earned', value: r.earned, color: context.earnedColor),
            ),
            Expanded(
              child: _Sum(label: r.isFinished ? 'You kept' : 'Until today', value: r.kept),
            ),
          ],
        ),
        const Gap.sm(),
        const Divider(),
        const Gap.sm(),
        MonthChart(
          months: r.months,
          selected: _month,
          onSelected: (int i) => setState(() => _month = i),
        ),
        const Gap(10),
        Semantics(
          liveRegion: true,
          child: NoteBox(
            quiet: true,
            text: context.tr('{month}: spent {spent}, earned {earned}', <String, Object>{
              'month': context.monthName(month.month),
              'spent': AppFormat.riel(month.spent),
              'earned': AppFormat.riel(month.earned),
            }),
          ),
        ),
      ],
    );
  }
}

class _Sum extends StatelessWidget {
  const _Sum({required this.label, required this.value, this.color});

  final String label;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Row(
        spacing: 6,
        children: <Widget>[
          if (color != null)
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
            ),
          Flexible(
            child: Text(
              context.tr(label),
              style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
            ),
          ),
        ],
      ),
      FittedBox(child: Text(AppFormat.riel(value), style: context.text.titleMedium)),
    ],
  );
}
