import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Signing in is the one thing that needs internet. Says so, and offers to
/// start without an account.
class OfflineNote extends StatelessWidget {
  const OfflineNote({super.key});

  Future<void> _start(BuildContext context) async {
    await context.read<AccountCubit>().lookAround();
    if (context.mounted) {
      await context.openFresh(AppRoute.home);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: <Widget>[
        NoteBox(
          title: context.tr('No internet now'),
          text: context.tr(
            'You need internet to sign in the first time. You can start without an account. What you write stays and goes to your account later.',
          ),
        ),
        AppButton.outlined(
          label: context.tr('Start without an account'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => _start(context),
        ),
      ],
    ),
  );
}
