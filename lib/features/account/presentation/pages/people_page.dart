import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountCubit cubit = context.watch<AccountCubit>();
    final Set<String> shared = cubit.state?.sharedWith ?? const <String>{};
    return AppPage(
      title: context.tr('Who can see my farms'),
      footer: <Widget>[
        AppButton(
          label: context.tr('Add a person'),
          icon: AppIcons.add,
          size: AppButtonSize.large,
          expand: true,
          onPressed: () =>
              AppToast.show(context, context.tr('Inviting people comes with the server')),
        ),
      ],
      children: <Widget>[
        Text(
          context.tr(
            'Nobody sees anything until you turn it on. You can turn it off again at any time.',
          ),
          style: context.text.bodyLarge,
        ),
        const Gap.md(),
        for (final FarmGuest guest in FarmGuest.values)
          SwitchRow(
            title: context.tr(guest.label),
            subtitle: context.tr(guest.description),
            value: shared.contains(guest.name),
            onChanged: cubit.state == null ? null : (_) => cubit.toggleGuest(guest),
          ),
        const Divider(),
        if (cubit.state == null) ...<Widget>[
          const Gap.md(),
          NoteBox(text: context.tr('Create an account first. Then you can share.')),
        ],
      ],
    );
  }
}
