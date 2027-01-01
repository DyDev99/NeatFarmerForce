import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/domain/sign_in_ways.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/photos/presentation/widgets/my_avatar.dart';
import 'package:nff_farmer_app/features/places/presentation/place_words.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final AccountCubit cubit = context.read<AccountCubit>();
    final int waiting = context.read<SyncCubit>().state.waiting;
    final bool yes = await ConfirmDialog.show(
      context,
      icon: AppIcons.signOut,
      title: context.tr('Sign out?'),
      message: !phoneSignIn && (cubit.state?.email.isEmpty ?? false)
          ? context.tr(
              'Signing in with a phone number is closed for now. If you sign out, you cannot open these farms until it is back.',
            )
          : waiting > 0
          ? context.tr(
              'Not everything is saved online yet. It stays on this phone. Do not remove the app, and sign in here again to send it.',
            )
          : context.tr('Your farms stay safe. Sign in with the same account to see them again.'),
      confirmLabel: context.tr('Sign out'),
      cancelLabel: context.tr('Stay'),
    );
    if (yes) {
      await cubit.signOut();
      if (context.mounted) {
        await context.openFresh(AppRoute.join);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Account? account = context.watch<AccountCubit>().state;
    return AppPage(
      hero: _Header(account: account),
      footer: <Widget>[
        if (account == null)
          AppButton(
            label: context.tr('Create an account'),
            size: AppButtonSize.large,
            expand: true,
            onPressed: () => context.open(AppRoute.register),
          )
        else
          TextButton.icon(
            onPressed: () => _signOut(context),
            icon: const Icon(AppIcons.signOut),
            label: Text(context.tr('Sign out')),
            style: TextButton.styleFrom(
              foregroundColor: context.tone(AppTone.warning).solid,
              textStyle: context.text.titleMedium,
            ),
          ),
      ],
      children: <Widget>[
        const Gap.sm(),
        for (final (IconData icon, String title, String text, AppRoute route)
            in const <(IconData, String, String, AppRoute)>[
              (AppIcons.chart, 'Season analysis', 'What you spent and earned', AppRoute.analysis),
              (
                AppIcons.people,
                'Who can see my farms',
                'Family, workers, cooperative',
                AppRoute.people,
              ),
              (AppIcons.notifications, 'Reminders', 'Water, weather, jobs', AppRoute.reminders),
              (AppIcons.settings, 'Settings', 'Theme, language, letter size', AppRoute.settings),
            ])
          SettingRow(
            icon: icon,
            title: context.tr(title),
            subtitle: context.tr(text),
            opensPage: true,
            onTap: () => context.open(route),
          ),
        SettingRow(
          icon: AppIcons.help,
          title: context.tr('Get help'),
          subtitle: context.tr('Call us or watch how it works'),
          onTap: () => AppToast.show(context, context.tr('Help comes in the next step')),
        ),
        const Divider(),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.account});

  final Account? account;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppLook.light.palette;
    final int farms = context.watch<FarmsCubit>().state.farms.length;
    final Account? a = account;
    final String place = <String>[
      ?context.watch<PlacesCubit>().state?.fullName(context, a?.placeCode ?? ''),
      context.tr('{n} farms', <String, Object>{'n': farms}),
    ].join('\n');
    final TextStyle light = context.text.bodyMedium!.copyWith(color: p.onPrimary);
    return Container(
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 20, 20, 24),
      decoration: BoxDecoration(
        color: p.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(72),
        ),
      ),
      child: Column(
        spacing: AppSpacing.sm,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                onPressed: context.back,
                tooltip: context.tr('Back'),
                color: p.onPrimary,
                constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                icon: const Icon(AppIcons.back),
              ),
              Expanded(
                child: Text(
                  context.tr('Profile'),
                  style: context.text.headlineMedium!.copyWith(color: p.onPrimary),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              spacing: 16,
              children: <Widget>[
                a == null ? const AppAvatar(name: '?', size: 84) : MyAvatar(name: a.name, size: 84),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        a?.name ?? context.tr('Guest'),
                        style: context.text.titleLarge!.copyWith(color: p.onPrimary),
                      ),
                      Text(a?.contact ?? context.tr('No account yet'), style: light),
                      Text(place, style: light),
                    ],
                  ),
                ),
                if (a != null)
                  RoundIconButton(
                    icon: AppIcons.edit,
                    label: context.tr('Change your details'),
                    onPressed: () => context.open(AppRoute.editProfile),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
