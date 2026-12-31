import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Six numbers from a text message. Used by registering and signing in.
class CodePage extends StatefulWidget {
  const CodePage({required this.isNewAccount, super.key});

  final bool isNewAccount;

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  final TextEditingController _code = TextEditingController();
  bool _tooShort = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _check() {
    setState(() => _tooShort = _code.text.length < 6);
    if (!_tooShort) {
      context.read<SignInBloc>().add(CodeEntered(_code.text));
    }
  }

  Future<void> _signedIn() async {
    final AccountCubit account = context.read<AccountCubit>();
    await account.load();
    if (mounted) {
      if (widget.isNewAccount) {
        await context.openFresh(AppRoute.aboutYou);
      } else {
        await context.openFresh(AppRoute.home);
      }
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SignInBloc, SignInState>(
    listenWhen: (SignInState a, SignInState b) => !b.withGoogle && a.step != b.step,
    listener: (BuildContext context, SignInState state) {
      if (state.step == SignInStep.done) {
        _signedIn();
      }
    },
    builder: (BuildContext context, SignInState state) {
      final String? error = _tooShort
          ? context.tr('Enter all 6 numbers')
          : state.wrongCode
          ? context.tr('This code is not right. Check the message.')
          : null;
      return AppPage(
        title: context.tr('Enter the code'),
        footer: <Widget>[
          AppButton(
            label: context.tr(widget.isNewAccount ? 'Go on' : 'Sign in'),
            size: AppButtonSize.large,
            expand: true,
            loading: state.busy,
            onPressed: _check,
          ),
        ],
        children: <Widget>[
          Text(
            context.tr('We sent 6 numbers to {phone}.', <String, Object>{
              'phone': state.account?.fullPhone ?? '',
            }),
            style: context.text.bodyLarge,
          ),
          const Gap.lg(),
          Text(context.tr('Code from the message'), style: context.text.titleSmall),
          const Gap.xs(),
          TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const <String>[AutofillHints.oneTimeCode],
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            onSubmitted: (_) => _check(),
            style: context.text.displaySmall!.copyWith(letterSpacing: 16),
            decoration: InputDecoration(
              hintText: '000000',
              hintStyle: context.text.displaySmall!.copyWith(
                letterSpacing: 16,
                color: context.colors.borderStrong,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              errorText: error,
            ),
          ),
          const Gap.md(),
          Row(
            children: <Widget>[
              Expanded(child: Text(context.tr('No message yet?'), style: context.text.bodyMedium)),
              AppButton.text(
                label: context.tr('Send it again'),
                onPressed: () => AppToast.success(context, context.tr('We sent a new code')),
              ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                textStyle: context.text.titleMedium,
              ),
              onPressed: context.back,
              child: Text(context.tr('Change the number')),
            ),
          ),
        ],
      );
    },
  );
}
