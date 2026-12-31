import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsCubit cubit = context.watch<SettingsCubit>();
    final AppSettings settings = cubit.state;
    return AppPage(
      title: context.tr('Language'),
      subtitle: 'ភាសា · 语言',
      footer: <Widget>[
        AppButton(
          label: context.tr('Done'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: context.back,
        ),
      ],
      children: <Widget>[
        for (final AppLanguage language in AppLanguage.values) ...<Widget>[
          _LanguageTile(
            language: language,
            selected: language == settings.language,
            onTap: () => cubit.update(settings.copyWith(language: language)),
          ),
          const Gap(10),
        ],
        if (settings.language == AppLanguage.chinese)
          const NoteBox(quiet: true, text: 'Chinese texts are not ready yet. You see English.'),
        const Gap.md(),
        Text(context.tr('Read aloud and listen in'), style: context.text.titleLarge),
        const Gap(10),
        AppSegmented<AppLanguage>(
          value: settings.voice,
          onChanged: (AppLanguage v) => cubit.update(settings.copyWith(voice: v)),
          options: <AppOption<AppLanguage>>[
            for (final AppLanguage l in AppLanguage.values)
              AppOption<AppLanguage>(value: l, label: context.tr(l.englishName)),
          ],
        ),
        const Gap.sm(),
        Text(
          context.tr('The voice can be in another language than the letters.'),
          style: context.text.bodyMedium,
        ),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.language, required this.selected, required this.onTap});

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? context.scheme.primaryContainer : context.colors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: context.shape.card,
        side: selected ? BorderSide(color: context.scheme.primary, width: 3) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      language.nativeName,
                      style: context.text.titleLarge!.copyWith(
                        color: selected
                            ? context.scheme.onPrimaryContainer
                            : context.scheme.onSurface,
                      ),
                    ),
                    Text(language.englishName, style: context.text.bodyMedium),
                  ],
                ),
              ),
              if (selected)
                CircleAvatar(
                  radius: 18,
                  backgroundColor: context.scheme.primary,
                  child: Icon(AppIcons.check, color: context.scheme.onPrimary),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
