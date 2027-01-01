import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/features/sync/presentation/sync_words.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// What is saved online, what waits, and a button to send it now.
class SyncSettings extends StatefulWidget {
  const SyncSettings({super.key});

  @override
  State<SyncSettings> createState() => _SyncSettingsState();
}

class _SyncSettingsState extends State<SyncSettings> {
  bool _busy = false;

  Future<void> _send() async {
    final SyncCubit sync = context.read<SyncCubit>();
    final AccountCubit account = context.read<AccountCubit>();
    setState(() => _busy = true);
    String? problem;
    try {
      await sync.sendNow();
      if (sync.state.online && sync.state.hasAccount && !sync.state.connected) {
        problem = await account.connect();
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
    if (mounted) {
      AppToast.show(context, problem == null ? context.syncLine(sync.state) : context.tr(problem));
    }
  }

  @override
  Widget build(BuildContext context) {
    final SyncState s = context.watch<SyncCubit>().state;
    final DateTime? last = s.lastSync;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(context.tr('Saved online'), style: context.text.titleLarge),
        const Gap.xs(),
        SettingRow(
          icon: s.online && s.connected ? AppIcons.cloudSave : AppIcons.offline,
          title: context.syncLine(s),
          subtitle: last == null
              ? context.tr('Not saved online yet')
              : context.tr('Last time: {time}', <String, Object>{
                  'time': context.whenWords(last, DateTime.now()),
                }),
        ),
        if (s.hasAccount) ...<Widget>[
          SettingRow(
            icon: AppIcons.send,
            title: context.tr('Waiting to be sent'),
            value: '${s.waiting}',
          ),
          const Gap.sm(),
          AppButton(
            label: context.tr('Send now'),
            icon: AppIcons.send,
            expand: true,
            loading: _busy || s.syncing,
            onPressed: _send,
          ),
        ],
      ],
    );
  }
}
