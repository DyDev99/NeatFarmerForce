import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class ChooseLanguagePage extends StatelessWidget {
  const ChooseLanguagePage({super.key});

  void _choose(BuildContext context, AppLanguage language) {
    final SettingsCubit cubit = context.read<SettingsCubit>();
    cubit.update(cubit.state.copyWith(language: language));
    context.open(AppRoute.onboarding);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    hero: HeroPhoto(
      asset: 'assets/images/rice_field.jpg',
      label: context.tr('Ripe rice under a wide sky'),
      height: 400,
      alignment: const Alignment(.56, 0),
    ),
    children: <Widget>[
      const Gap.md(),
      const Align(alignment: Alignment.centerLeft, child: AppLogo()),
      const Gap.md(),
      Text('ជ្រើសរើសភាសា\nChoose your language', style: context.text.headlineMedium),
      const Gap.md(),
      for (final AppLanguage language in AppLanguage.values) ...<Widget>[
        _LanguageButton(language: language, onTap: () => _choose(context, language)),
        const Gap.sm(),
      ],
    ],
  );
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.language, required this.onTap});

  final AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool first = language == AppLanguage.khmer;
    final Color ink = first ? context.scheme.onPrimary : context.colors.heading;
    return Material(
      color: first ? context.scheme.primary : context.scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: context.shape.control,
        side: BorderSide(color: context.scheme.primary, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  language.nativeName,
                  style: context.text.titleLarge!.copyWith(color: ink),
                ),
              ),
              Icon(AppIcons.chevron, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}
