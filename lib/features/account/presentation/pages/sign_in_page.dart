import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/sign_in_ways.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/google_button.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/link_line.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/offline_note.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/phone_field.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// Signing in, and the same page when the number is not known.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _phone = TextEditingController();
  bool _unknown = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _send() {
    if (_form.currentState!.validate()) {
      context.read<SignInBloc>().add(SignInAsked(_phone.text));
    }
  }

  void _tryAgain() {
    _phone.clear();
    setState(() => _unknown = false);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SignInBloc, SignInState>(
    listenWhen: (SignInState a, SignInState b) =>
        !b.withGoogle && (a.step != b.step || a.busy != b.busy),
    listener: (BuildContext context, SignInState state) {
      if (!(ModalRoute.of(context)?.isCurrent ?? false) || state.busy) {
        return;
      }
      if (state.step == SignInStep.unknownNumber) {
        setState(() => _unknown = true);
      } else if (state.step == SignInStep.codeSent) {
        context.open(AppRoute.signInCode);
      }
    },
    builder: (BuildContext context, SignInState state) => Form(
      key: _form,
      child: AppPage(
        title: context.tr('Welcome back'),
        subtitle: context.tr(
          phoneSignIn ? 'Use your phone number or Google' : 'Use your Google account',
        ),
        bodyGap: AppSpacing.lg,
        footer: _unknown
            ? <Widget>[
                AppButton(
                  label: context.tr('Create an account'),
                  size: AppButtonSize.large,
                  expand: true,
                  onPressed: () => context.openInstead(AppRoute.register),
                ),
                AppButton.outlined(
                  label: context.tr('Try another number'),
                  size: AppButtonSize.large,
                  expand: true,
                  onPressed: _tryAgain,
                ),
              ]
            : <Widget>[
                if (phoneSignIn)
                  AppButton(
                    label: context.tr('Send me a code'),
                    size: AppButtonSize.large,
                    expand: true,
                    loading: state.busy && !state.withGoogle,
                    onPressed: _send,
                  ),
                const GoogleButton(),
                LinkLine(
                  question: context.tr('New here?'),
                  link: context.tr('Create an account'),
                  onTap: () => context.openInstead(AppRoute.register),
                ),
              ],
        children: <Widget>[
          if (state.offline) const OfflineNote(),
          if (phoneSignIn) PhoneField(controller: _phone, onSubmitted: (_) => _send()),
          if (_unknown)
            Semantics(
              liveRegion: true,
              child: NoteBox(
                title: context.tr('We do not know this number'),
                text: context.tr(
                  'Check each number. If you are new here, create an account with it.',
                ),
              ),
            )
          else
            NoteBox(
              quiet: true,
              title: context.tr('New phone?'),
              text: context.tr(
                phoneSignIn
                    ? 'Use your old number. Your farms and records come back.'
                    : 'Use the same Google account. Your farms and records come back.',
              ),
            ),
          if (!_unknown)
            Text(
              context.tr(
                'New here with Google? By going on you agree to the rules and the privacy notice.',
              ),
              style: context.text.bodyMedium,
            ),
        ],
      ),
    ),
  );
}
