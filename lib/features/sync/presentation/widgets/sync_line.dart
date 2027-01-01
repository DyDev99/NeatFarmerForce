import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/features/sync/presentation/sync_words.dart';

/// A small quiet line above the tabs. It only shows when there is something
/// to say, and it never stops anyone from working.
class SyncLine extends StatefulWidget {
  const SyncLine({super.key});

  @override
  State<SyncLine> createState() => _SyncLineState();
}

class _SyncLineState extends State<SyncLine> {
  Timer? _timer;
  bool _justSaved = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showSaved() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 4), () => setState(() => _justSaved = false));
    setState(() => _justSaved = true);
  }

  static bool _isDone(SyncState s) => s.online && s.connected && s.waiting == 0;

  @override
  Widget build(BuildContext context) => BlocConsumer<SyncCubit, SyncState>(
    listenWhen: (SyncState a, SyncState b) => a.waiting > 0 && _isDone(b),
    listener: (_, _) => _showSaved(),
    builder: (BuildContext context, SyncState s) {
      final bool failed = s.online && s.connected && s.failed && s.waiting > 0 && !s.syncing;
      final bool show = !s.online || (s.hasAccount && s.waiting > 0) || _justSaved;
      if (!show) {
        return const SizedBox(width: double.infinity);
      }
      final TextStyle style = context.text.bodyMedium!;
      return Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          color: context.colors.surfaceMuted,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            spacing: AppSpacing.xs,
            children: <Widget>[
              Icon(
                s.online && s.waiting == 0 ? AppIcons.success : AppIcons.offline,
                size: AppIcons.sm,
                color: style.color,
              ),
              Expanded(
                child: Text(
                  <String>[
                    s.online ? context.syncLine(s) : context.tr(noInternet),
                    if (!s.online && s.hasAccount && s.waiting > 0) context.willBeSent(s.waiting),
                  ].join('\n'),
                  style: style,
                ),
              ),
              if (failed)
                TextButton(
                  onPressed: context.read<SyncCubit>().sendNow,
                  child: Text(context.tr('Try again')),
                ),
            ],
          ),
        ),
      );
    },
  );
}
