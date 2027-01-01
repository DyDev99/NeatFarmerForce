import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class JoinPage extends StatelessWidget {
  const JoinPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    hero: HeroPhoto(
      asset: 'assets/images/onboarding_1.jpg',
      label: context.tr('Rice fields of different ages along a path at sunrise'),
      alignment: const Alignment(-.4, -.2),
    ),
    footer: <Widget>[
      AppButton(
        label: context.tr('Create an account'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => context.open(AppRoute.register),
      ),
      AppButton.outlined(
        label: context.tr('I have an account'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => context.open(AppRoute.signIn),
      ),
      AppButton.text(
        label: context.tr('Look around first'),
        expand: true,
        onPressed: () async {
          await context.read<AccountCubit>().lookAround();
          if (context.mounted) {
            await context.openFresh(AppRoute.home);
          }
        },
      ),
    ],
    children: <Widget>[
      const Gap.md(),
      const Align(alignment: Alignment.centerLeft, child: AppLogo()),
      const Gap.md(),
      Text(context.tr('Start with your own account'), style: context.text.headlineMedium),
      const Gap.xs(),
      Text(
        context.tr('Your farms stay safe if you lose your phone.'),
        style: context.text.bodyLarge,
      ),
    ],
  );
}
