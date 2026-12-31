import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsCubit cubit = context.watch<SettingsCubit>();
    final AppSettings settings = cubit.state;
    return AppPage(
      title: context.tr('Reminders'),
      subtitle: context.tr('What we may tell you'),
      footer: <Widget>[
        AppButton(
          label: context.tr('Done'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: context.back,
        ),
      ],
      children: <Widget>[
        for (final ReminderKind kind in ReminderKind.values)
          SwitchRow(
            title: context.tr(kind.label),
            subtitle: context.tr(kind.description),
            value: settings.reminders.contains(kind),
            onChanged: (_) => cubit.toggleReminder(kind),
          ),
        const Divider(),
        const Gap(28),
        Text(context.tr('Send them in the'), style: context.text.titleLarge),
        const Gap(10),
        AppSegmented<ReminderTime>(
          value: settings.reminderTime,
          onChanged: (ReminderTime t) => cubit.update(settings.copyWith(reminderTime: t)),
          options: <AppOption<ReminderTime>>[
            for (final ReminderTime t in ReminderTime.values)
              AppOption<ReminderTime>(value: t, label: context.tr(t.label)),
          ],
        ),
        const Gap.sm(),
        Text(context.tr('Never between 20:00 and 5:00.'), style: context.text.bodyMedium),
      ],
    );
  }
}
