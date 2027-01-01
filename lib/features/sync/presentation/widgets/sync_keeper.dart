import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';

/// Syncs when the app comes back, and shows settings that came from another
/// phone.
class SyncKeeper extends StatefulWidget {
  const SyncKeeper({required this.child, super.key});

  final Widget child;

  @override
  State<SyncKeeper> createState() => _SyncKeeperState();
}

class _SyncKeeperState extends State<SyncKeeper> {
  late final AppLifecycleListener _life = AppLifecycleListener(
    onResume: () => context.read<SyncCubit>().sendNow(),
  );

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<SyncCubit, SyncState>(
    listenWhen: (SyncState a, SyncState b) => a.settingsRead != b.settingsRead,
    listener: (BuildContext context, _) {
      context.read<SettingsCubit>().load();
      context.read<AccountCubit>().load();
    },
    child: widget.child,
  );
}
