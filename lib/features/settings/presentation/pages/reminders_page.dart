import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/weather/domain/weather_notice.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  /// Null until the phone answers.
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    _run(locator<NoticeSender>().isAllowed);
  }

  Future<bool?> _run(Future<bool> Function() question) async {
    bool? answer;
    try {
      answer = await question();
    } on Object {
      // A phone without notifications.
    }
    if (mounted) {
      setState(() => _allowed = answer);
    }
    return answer;
  }

  Future<void> _ask() async {
    final bool? allowed = await _run(locator<NoticeSender>().ask);
    if (!(allowed ?? true) && mounted) {
      AppToast.show(context, context.tr('Allow notifications for this app in the phone settings.'));
    }
  }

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
        if (_allowed == false && settings.reminders.isNotEmpty) ...<Widget>[
          NoteBox(title: context.tr('The phone does not show our messages yet.')),
          const Gap(10),
          AppButton(
            label: context.tr('Allow messages'),
            icon: AppIcons.notifications,
            expand: true,
            onPressed: _ask,
          ),
          const Gap(20),
        ],
        for (final ReminderKind kind in ReminderKind.values)
          SwitchRow(
            title: context.tr(kind.label),
            subtitle: context.tr(kind.description),
            value: settings.reminders.contains(kind),
            onChanged: (bool on) {
              cubit.toggleReminder(kind);
              if (on && _allowed == false) {
                _ask();
              }
            },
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
        Text(
          context.tr('At {time}. One weather message a day at most.', <String, Object>{
            'time': '${settings.reminderTime.hour}:00',
          }),
          style: context.text.bodyMedium,
        ),
        Text(context.tr('Never between 20:00 and 5:00.'), style: context.text.bodyMedium),
      ],
    );
  }
}
