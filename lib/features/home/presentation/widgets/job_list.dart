import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/home/domain/farm_job.dart';
import 'package:nff_farmer_app/features/home/presentation/cubit/jobs_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class JobList extends StatelessWidget {
  const JobList({super.key});

  static String _heading(BuildContext context, JobsState state) => state.jobs.isEmpty
      ? context.tr('No jobs for today')
      : switch (state.left) {
          0 => context.tr('All jobs are done'),
          1 => context.tr('1 job left today'),
          final int n => context.tr('{n} jobs left today', <String, Object>{'n': n}),
        };

  @override
  Widget build(BuildContext context) => BlocBuilder<JobsCubit, JobsState>(
    builder: (BuildContext context, JobsState state) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: state.status.isBusy && state.jobs.isEmpty
          ? const AppSkeletonList(rows: 3)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(_heading(context, state), style: context.text.titleLarge),
                ),
                for (final FarmJob job in state.jobs)
                  _JobRow(job: job, onTap: () => context.read<JobsCubit>().toggle(job)),
              ],
            ),
    ),
  );
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job, required this.onTap});

  final FarmJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: job.done,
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
            LeafCheck(checked: job.done),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr(job.title),
                    style: context.text.titleMedium!.copyWith(
                      color: job.done ? context.colors.textMuted : null,
                    ),
                  ),
                  Text(context.tr(job.farmName), style: context.text.bodyMedium),
                ],
              ),
            ),
            Text(context.tr(job.when), style: context.text.bodyMedium),
          ],
        ),
      ),
    ),
  );
}
