import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/farm_words.dart';
import 'package:nff_farmer_app/features/records/domain/work_record.dart';
import 'package:nff_farmer_app/features/records/presentation/cubit/record_form_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Which farm, how much, and what it cost. Filled in with usual values, so
/// most records need only one tap.
class RecordDetailsPage extends StatelessWidget {
  const RecordDetailsPage({required this.kind, super.key, this.farmId});

  final WorkKind kind;
  final String? farmId;

  @override
  Widget build(BuildContext context) => BlocProvider<RecordFormCubit>(
    create: (BuildContext context) => locator<RecordFormCubit>(
      param1: kind,
      param2: farmId ?? context.read<FarmsCubit>().state.farms.firstOrNull?.id,
    ),
    child: const _DetailsView(),
  );
}

class _DetailsView extends StatelessWidget {
  const _DetailsView();

  @override
  Widget build(BuildContext context) => BlocConsumer<RecordFormCubit, RecordFormState>(
    listenWhen: (RecordFormState a, RecordFormState b) =>
        (!a.saved && b.saved) || (!a.cameraProblem && b.cameraProblem),
    listener: (BuildContext context, RecordFormState state) => state.saved
        ? context.openInstead(AppRoute.saved)
        : AppToast.show(
            context,
            context.tr('The camera did not open. Allow it in the settings of your phone.'),
          ),
    builder: (BuildContext context, RecordFormState state) {
      final RecordFormCubit cubit = context.read<RecordFormCubit>();
      final List<Farm> farms = context.watch<FarmsCubit>().state.farms;
      return AppPage(
        title: context.tr(state.kind.label),
        subtitle: context.tr('Today, {date}', <String, Object>{
          'date': context.dayAndMonth(AppClock.now()),
        }),
        bodyGap: 28,
        footer: <Widget>[
          AppButton(
            label: context.tr('Save'),
            size: AppButtonSize.large,
            expand: true,
            onPressed: state.farmId == null ? null : cubit.save,
          ),
        ],
        children: <Widget>[
          _FarmChoice(farms: farms, selected: state.farmId, onChosen: cubit.chooseFarm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: <Widget>[
              Text(context.tr(state.kind.question), style: context.text.titleLarge),
              AppStepper(
                value: '${state.amount}',
                unit: context.tr(state.kind.unitFor(state.amount)),
                onLess: state.amount > 1 ? cubit.less : null,
                onMore: cubit.more,
              ),
            ],
          ),
          _MoneyRow(kind: state.kind, onChanged: cubit.setMoney, onPhoto: cubit.takePhoto),
          if (state.photos.isNotEmpty)
            _NewPhotos(photos: state.photos, onRemove: cubit.removePhoto),
        ],
      );
    },
  );
}

class _FarmChoice extends StatelessWidget {
  const _FarmChoice({required this.farms, required this.selected, required this.onChosen});

  final List<Farm> farms;
  final String? selected;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: <Widget>[
      Text(context.tr('Which farm?'), style: context.text.titleLarge),
      if (farms.isEmpty)
        DashedButton(
          label: context.tr('Add a farm first'),
          icon: AppIcons.add,
          onPressed: () => context.open(AppRoute.land),
        ),
      for (final Farm farm in farms)
        OptionButton(
          centered: false,
          label: farm.crop.name == farm.id
              ? farm.title(context)
              : '${farm.title(context)}, ${context.tr(farm.crop.label).toLowerCase()}',
          selected: farm.id == selected,
          onTap: () => onChosen(farm.id),
        ),
    ],
  );
}

/// Photos that are not saved yet. Tap one to take it away.
class _NewPhotos extends StatelessWidget {
  const _NewPhotos({required this.photos, required this.onRemove});

  final List<Uint8List> photos;
  final ValueChanged<Uint8List> onRemove;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: <Widget>[
      for (final Uint8List photo in photos)
        Semantics(
          button: true,
          label: context.tr('Remove this photo'),
          child: InkWell(
            onTap: () => onRemove(photo),
            child: Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: context.shape.small,
                  child: Image.memory(
                    photo,
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                    cacheWidth: 288,
                    excludeFromSemantics: true,
                  ),
                ),
                const Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.black54,
                    child: Icon(AppIcons.close, size: AppIcons.sm, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.kind, required this.onChanged, required this.onPhoto});

  final WorkKind kind;
  final ValueChanged<String> onChanged;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: AppSpacing.sm,
    children: <Widget>[
      Expanded(
        child: AppTextField(
          label: context.tr(kind.earns ? 'What did you sell it for?' : 'What did it cost?'),
          initialValue: AppFormat.riel(kind.usualCost),
          suffixText: context.tr('riel'),
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[const ThousandsFormatter()],
          onChanged: onChanged,
        ),
      ),
      SizedBox(
        width: 104,
        height: 62,
        child: FilledButton(
          onPressed: onPhoto,
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: context.colors.quiet,
            foregroundColor: context.colors.heading,
            textStyle: context.text.titleSmall,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[const Icon(AppIcons.camera), Text(context.tr('Photo'))],
          ),
        ),
      ),
    ],
  );
}
