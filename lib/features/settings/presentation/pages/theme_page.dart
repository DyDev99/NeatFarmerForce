import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/settings/presentation/setting_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Changes show at once on the whole page, so a farmer sees what he gets.
class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsCubit cubit = context.watch<SettingsCubit>();
    final AppSettings settings = cubit.state;
    return AppPage(
      title: context.tr('Theme'),
      footer: <Widget>[
        AppButton(
          label: context.tr('Use this'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: context.back,
        ),
      ],
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: <Widget>[
            for (final AppLook look in AppLook.values)
              Expanded(
                child: _LookTile(
                  look: look,
                  selected: look == settings.look,
                  onTap: () => cubit.update(settings.copyWith(look: look)),
                ),
              ),
          ],
        ),
        const Gap.sm(),
        Text(
          context.tr(settings.look.about),
          style: context.text.bodyMedium!.copyWith(color: context.scheme.onSurface),
        ),
        const Gap(28),
        Text(context.tr('Letter size'), style: context.text.titleLarge),
        const Gap(10),
        Row(
          spacing: 10,
          children: <Widget>[
            for (final LetterSize size in LetterSize.values)
              Expanded(
                child: _SizeTile(
                  size: size,
                  selected: size == settings.letterSize,
                  onTap: () => cubit.update(settings.copyWith(letterSize: size)),
                ),
              ),
          ],
        ),
        const Gap(28),
        Text(context.tr('How it looks'), style: context.text.titleLarge),
        const Gap(10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: context.colors.surfaceMuted,
            borderRadius: context.shape.card,
            border: settings.look == AppLook.strongSun ? Border.all(width: 2) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(context.tr('Let water in'), style: context.text.titleMedium),
              Text(
                '${context.tr('Canal field')}, ${context.tr('by 9:00')}',
                style: context.text.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LookTile extends StatelessWidget {
  const _LookTile({required this.look, required this.selected, required this.onTap});

  final AppLook look;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = look.palette;
    Widget block(Color color, double height, {double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: context.shape.control,
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
          decoration: BoxDecoration(
            borderRadius: context.shape.control,
            border: Border.all(
              width: 3,
              color: selected ? context.colors.heading : Colors.transparent,
            ),
          ),
          child: Column(
            spacing: AppSpacing.xs,
            children: <Widget>[
              Container(
                height: 92,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.background,
                  borderRadius: context.shape.small,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: <Widget>[
                    Align(alignment: Alignment.centerLeft, child: block(p.heading, 9, width: 44)),
                    Expanded(child: block(p.quiet, 20)),
                    block(p.primary, 16),
                  ],
                ),
              ),
              Text(
                context.tr(look.label),
                textAlign: TextAlign.center,
                style: context.text.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizeTile extends StatelessWidget {
  const _SizeTile({required this.size, required this.selected, required this.onTap});

  final LetterSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.tr(size.label),
    selected: selected,
    button: true,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: context.shape.control,
      child: Container(
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: context.shape.control,
          border: Border.all(
            width: 3,
            color: selected ? context.colors.heading : context.colors.border,
          ),
        ),
        child: Text(
          'Aa',
          textScaler: TextScaler.noScaling,
          style: context.text.titleLarge!.copyWith(
            fontSize: switch (size) {
              LetterSize.small => 16,
              LetterSize.normal => 20,
              LetterSize.large => 26,
            },
          ),
        ),
      ),
    ),
  );
}
