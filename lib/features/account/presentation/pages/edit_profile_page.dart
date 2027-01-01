import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/photos/presentation/widgets/my_avatar.dart';
import 'package:nff_farmer_app/features/places/presentation/place_fields.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final Future<void> _ready = context.read<AccountCubit>().ready;

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (_, AsyncSnapshot<void> s) =>
        s.connectionState == ConnectionState.done ? const _EditForm() : const Scaffold(),
  );
}

class _EditForm extends StatefulWidget {
  const _EditForm();

  @override
  State<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends State<_EditForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final Account _account = context.read<AccountCubit>().state ?? const Account(name: '');
  late final TextEditingController _name = TextEditingController(text: _account.name);
  late String _place = _account.placeCode;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      return;
    }
    await context.read<AccountCubit>().save(
      _account.copyWith(name: _name.text.trim(), placeCode: _place),
    );
    if (mounted) {
      AppToast.success(context, context.tr('Saved'));
      context.back();
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: AppPage(
      title: context.tr('Your details'),
      bodyGap: 20,
      footer: <Widget>[
        AppButton(
          label: context.tr('Save'),
          size: AppButtonSize.large,
          expand: true,
          onPressed: _save,
        ),
      ],
      children: <Widget>[
        Row(
          spacing: 16,
          children: <Widget>[
            InkWell(
              borderRadius: context.shape.control,
              onTap: () => changeMyPhoto(context),
              child: MyAvatar(name: _account.name, size: 96),
            ),
            Flexible(
              child: AppButton.text(
                label: context.tr('Change photo'),
                onPressed: () => changeMyPhoto(context),
              ),
            ),
          ],
        ),
        AppTextField(
          label: context.tr('Name'),
          controller: _name,
          validator: (String? v) => (v ?? '').trim().isEmpty ? context.tr('Enter your name') : null,
        ),
        PlaceFields(code: _place, onChanged: (String code) => setState(() => _place = code)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              context.tr(_account.phone.isEmpty ? 'Google account' : 'Phone number'),
              style: context.text.titleLarge,
            ),
            Row(
              children: <Widget>[
                Expanded(child: Text(_account.contact, style: context.text.bodyLarge)),
                AppButton.text(
                  label: context.tr('Change'),
                  onPressed: () => AppToast.show(
                    context,
                    context.tr('A new number needs a code. This comes with the server.'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
