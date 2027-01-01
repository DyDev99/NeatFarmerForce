import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/settings/presentation/setting_words.dart';
import 'package:nff_farmer_app/features/sync/presentation/widgets/sync_settings.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _later(BuildContext context) =>
      AppToast.show(context, context.tr('This comes with the server'));

  Future<void> _delete(BuildContext context) async {
    final bool yes = await ConfirmDialog.show(
      context,
      icon: AppIcons.delete,
      danger: true,
      title: context.tr('Delete my account?'),
      message: context.tr('All farms and records are removed. You cannot get them back.'),
      confirmLabel: context.tr('Delete my account'),
      cancelLabel: context.tr('Keep it'),
    );
    if (yes && context.mounted) {
      _later(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppSettings settings = context.watch<SettingsCubit>().state;
    return AppPage(
      title: context.tr('Settings'),
      children: <Widget>[
        SettingRow(
          icon: AppIcons.sun,
          title: context.tr('Theme'),
          value: context.tr(settings.look.label),
          opensPage: true,
          onTap: () => context.open(AppRoute.theme),
        ),
        SettingRow(
          icon: AppIcons.language,
          title: context.tr('Language'),
          value: settings.language.nativeName,
          opensPage: true,
          onTap: () => context.open(AppRoute.language),
        ),
        SettingRow(
          icon: AppIcons.notifications,
          title: context.tr('Reminders'),
          value: context.tr('{n} on', <String, Object>{'n': settings.reminders.length}),
          opensPage: true,
          onTap: () => context.open(AppRoute.reminders),
        ),
        SettingRow(
          icon: AppIcons.ruler,
          title: context.tr('Land size'),
          value: context.tr('Hectares'),
        ),
        SettingRow(
          icon: AppIcons.cloudSave,
          title: context.tr('Send photos'),
          value: context.tr(settings.photosOnWifiOnly ? 'Only on Wi-Fi' : 'Always'),
          onTap: () => context.read<SettingsCubit>().update(
            settings.copyWith(photosOnWifiOnly: !settings.photosOnWifiOnly),
          ),
        ),
        const Divider(),
        const Gap(28),
        const SyncSettings(),
        const Gap(28),
        Text(context.tr('Your account'), style: context.text.titleLarge),
        const Gap.xs(),
        SettingRow(
          icon: AppIcons.lock,
          title: context.tr('Privacy'),
          subtitle: context.tr('What we keep, and why'),
          onTap: () => _later(context),
        ),
        SettingRow(
          icon: AppIcons.download,
          title: context.tr('Copy of my records'),
          subtitle: context.tr('Get everything as a file'),
          onTap: () => _later(context),
        ),
        SettingRow(
          icon: AppIcons.delete,
          title: context.tr('Delete my account'),
          subtitle: context.tr('Removes all farms and records'),
          danger: true,
          onTap: () => _delete(context),
        ),
        const Divider(),
        const Gap.lg(),
        // For developers and designers: every component in one place.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => context.open(AppRoute.uiKit),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              foregroundColor: context.colors.textMuted,
              textStyle: context.text.bodyMedium,
            ),
            child: Text(context.tr('NFF, version 1.0. See the UI kit')),
          ),
        ),
      ],
    );
  }
}
