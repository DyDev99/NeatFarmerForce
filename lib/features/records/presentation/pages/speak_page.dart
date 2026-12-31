import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/diary_cubit.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/speak_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class SpeakPage extends StatelessWidget {
  const SpeakPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SpeakCubit>(
    create: (_) => SpeakCubit()..listen(),
    child: BlocBuilder<SpeakCubit, HeardWork?>(
      builder: (BuildContext context, HeardWork? heard) => _SpeakView(heard: heard),
    ),
  );
}

class _SpeakView extends StatelessWidget {
  const _SpeakView({required this.heard});

  /// Null while the app still listens.
  final HeardWork? heard;

  Future<void> _save(BuildContext context, HeardWork work, String farmId) async {
    await context.read<DiaryCubit>().add(
      WorkRecord(
        id: 'record-${DateTime.now().microsecondsSinceEpoch}',
        farmId: farmId,
        kind: work.kind,
        amount: work.amount,
        cost: work.cost,
        at: AppClock.now(),
      ),
    );
    if (context.mounted) {
      await context.openInstead(AppRoute.saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final HeardWork? work = heard;
    final FarmsState farms = context.watch<FarmsCubit>().state;
    final Farm? farm = work == null ? null : farms.byId(work.farmId) ?? farms.farms.firstOrNull;
    return AppPage(
      title: context.tr('Say what you did'),
      footer: <Widget>[
        if (work != null)
          AppButton(
            label: context.tr('Yes, save'),
            icon: AppIcons.check,
            size: AppButtonSize.large,
            expand: true,
            onPressed: farm == null ? null : () => _save(context, work, farm.id),
          ),
        AppButton.text(
          label: context.tr(work == null ? 'Choose with pictures' : 'No, let me choose'),
          expand: true,
          onPressed: () => context.openInstead(AppRoute.record),
        ),
      ],
      children: <Widget>[
        Center(
          child: _Microphone(listening: work == null, onTap: context.read<SpeakCubit>().listen),
        ),
        const Gap.md(),
        const Center(child: _VoiceWave()),
        const Gap.sm(),
        Semantics(
          liveRegion: true,
          child: Text(
            work == null ? context.tr('Listening…') : '“${context.tr(work.sentence)}”',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge!.copyWith(fontSize: 20),
          ),
        ),
        const Gap(20),
        if (work != null) _CheckCard(work: work, farm: farm),
      ],
    );
  }
}

class _Microphone extends StatelessWidget {
  const _Microphone({required this.listening, required this.onTap});

  final bool listening;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.tr(listening ? 'Listening…' : 'Say it again'),
    child: InkResponse(
      onTap: listening ? null : onTap,
      child: AnimatedContainer(
        duration: AppMotion.of(context, const Duration(milliseconds: 500)),
        width: listening ? 200 : 168,
        height: listening ? 200 : 168,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.accent.withValues(alpha: .4),
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 136,
          height: 136,
          decoration: BoxDecoration(color: context.colors.accent, shape: BoxShape.circle),
          child: Icon(AppIcons.microphone, size: 72, color: context.colors.onAccent),
        ),
      ),
    ),
  );
}

class _VoiceWave extends StatelessWidget {
  const _VoiceWave();

  static const List<double> _heights = <double>[
    8, 16, 23, 14, 28, 20, 10, 28, 18, 34, 22, 12, 26, 16, 10, 6, //
  ];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 7,
      children: <Widget>[
        for (final double h in _heights)
          Container(
            width: 5,
            height: h,
            decoration: BoxDecoration(
              color: context.colors.heading,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    ),
  );
}

class _CheckCard extends StatelessWidget {
  const _CheckCard({required this.work, required this.farm});

  final HeardWork work;
  final Farm? farm;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
    decoration: BoxDecoration(color: context.colors.surfaceMuted, borderRadius: context.shape.card),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(context.tr('Did we hear this right?'), style: context.text.titleLarge),
        const Gap.xs(),
        _line(
          context,
          'Work',
          context.tr('{work}, {n} {unit}', <String, Object>{
            'work': context.tr(work.kind.label),
            'n': work.amount,
            'unit': context.tr(work.kind.unitFor(work.amount)),
          }),
        ),
        _line(context, 'Farm', farm?.title(context) ?? '-'),
        _line(context, 'Cost', '${AppFormat.riel(work.cost)} ${context.tr('riel')}'),
      ],
    ),
  );

  Widget _line(BuildContext context, String label, String value) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.border)),
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: <Widget>[
        Text(context.tr(label), style: context.text.bodyMedium),
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: context.text.titleMedium),
        ),
      ],
    ),
  );
}
