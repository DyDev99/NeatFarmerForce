import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/sign_in_ways.dart';
import 'package:nff_farmer_app/features/account/presentation/bloc/sign_in_bloc.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/google_button.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/link_line.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/offline_note.dart';
import 'package:nff_farmer_app/features/account/presentation/widgets/phone_field.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _agreed = false;
  bool _asked = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _send() {
    setState(() => _asked = true);
    if (_form.currentState!.validate() && _agreed) {
      context.read<SignInBloc>().add(RegisterAsked(name: _name.text, phone: _phone.text));
    }
  }

  /// Google gives the name, so only the agreement is needed.
  bool _checkAgreed() {
    setState(() => _asked = true);
    return _agreed;
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SignInBloc, SignInState>(
    listenWhen: (SignInState a, SignInState b) => !b.withGoogle && a.busy && !b.busy,
    listener: (BuildContext context, SignInState state) {
      if (state.step == SignInStep.codeSent && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.open(AppRoute.registerCode);
      }
    },
    builder: (BuildContext context, SignInState state) => Form(
      key: _form,
      child: AppPage(
        title: context.tr('Create an account'),
        subtitle: context.tr('No password to remember'),
        bodyGap: AppSpacing.lg,
        footer: <Widget>[
          if (phoneSignIn)
            AppButton(
              label: context.tr('Send me a code'),
              size: AppButtonSize.large,
              expand: true,
              loading: state.busy && !state.withGoogle,
              onPressed: _send,
            ),
          GoogleButton(mayStart: _checkAgreed),
          LinkLine(
            question: context.tr('Been here before?'),
            link: context.tr('Sign in'),
            onTap: () => context.openInstead(AppRoute.signIn),
          ),
        ],
        children: <Widget>[
          if (state.offline) const OfflineNote(),
          // Google gives the name.
          if (phoneSignIn) ...<Widget>[
            AppTextField(
              label: context.tr('Your name'),
              controller: _name,
              hint: 'Sok',
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              validator: (String? v) =>
                  (v ?? '').trim().isEmpty ? context.tr('Enter your name') : null,
            ),
            PhoneField(controller: _phone, onSubmitted: (_) => _send()),
          ],
          AgreeBox(
            value: _agreed,
            label: context.tr('I agree to the rules and the privacy notice.'),
            errorText: _asked && !_agreed ? context.tr('Tap the box first, if you agree.') : null,
            onChanged: (bool v) => setState(() => _agreed = v),
          ),
        ],
      ),
    ),
  );
}
