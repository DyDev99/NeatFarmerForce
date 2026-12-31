import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Registers or signs in with a Google account, then opens the right page:
/// home for someone we know, a few questions for someone new.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, this.mayStart});

  /// Asked before Google opens, for example to check the agreement.
  final bool Function()? mayStart;

  /// Google wants its own "G" on this button. Download it from Google's
  /// branding page, put it in `assets/images/` and write its path here.
  static const String? logo = null;

  Future<void> _done(BuildContext context, SignInState state) async {
    await context.read<AccountCubit>().load();
    if (context.mounted) {
      await context.openFresh(state.isNew ? AppRoute.aboutYou : AppRoute.home);
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SignInBloc, SignInState>(
    listenWhen: (SignInState a, SignInState b) => a.withGoogle && a.busy && !b.busy,
    listener: (BuildContext context, SignInState state) {
      if (state.step == SignInStep.done) {
        _done(context, state);
      } else if (state.googleProblem != null) {
        AppToast.error(context, context.tr(state.googleProblem!.message));
      }
    },
    builder: (BuildContext context, SignInState state) {
      final bool busy = state.busy && state.withGoogle;
      return OutlinedButton(
        onPressed: state.busy
            ? null
            : () {
                if (mayStart?.call() ?? true) {
                  context.read<SignInBloc>().add(const GoogleAsked());
                }
              },
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 60),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: context.text.labelLarge,
        ),
        child: busy
            ? const AppSpinner(size: 22)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.sm,
                children: <Widget>[
                  if (logo != null)
                    Image.asset(logo!, width: 24, height: 24, excludeFromSemantics: true),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(context.tr('Continue with Google')),
                    ),
                  ),
                ],
              ),
      );
    },
  );
}
