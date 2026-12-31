import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class AccountReadyPage extends StatelessWidget {
  const AccountReadyPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    hero: const PlantPanel(picture: 'assets/images/stage_rice_1.webp'),
    footer: <Widget>[
      AppButton(
        label: context.tr('Add my farms'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => context.open(AppRoute.crops),
      ),
      AppButton.secondary(
        label: context.tr('Later, show me the app'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: () => context.openFresh(AppRoute.home),
      ),
    ],
    children: <Widget>[
      const Gap.lg(),
      Text(
        context.tr('Welcome, {name}. Your account is ready.', <String, Object>{
          'name': context.read<AccountCubit>().state?.name ?? 'Sok',
        }),
        style: context.text.headlineMedium,
      ),
      const Gap.xs(),
      Text(
        context.tr('Now tell us what you grow. It takes about two minutes.'),
        style: context.text.bodyLarge,
      ),
    ],
  );
}
