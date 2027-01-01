import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/photos/presentation/widgets/my_avatar.dart';
import 'package:nff_farmer_app/features/places/presentation/place_fields.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class AboutYouPage extends StatefulWidget {
  const AboutYouPage({super.key});

  @override
  State<AboutYouPage> createState() => _AboutYouPageState();
}

class _AboutYouPageState extends State<AboutYouPage> {
  String _place = '';

  Future<void> _save() async {
    final AccountCubit cubit = context.read<AccountCubit>();
    final Account? account = cubit.state;
    if (account != null) {
      await cubit.save(account.copyWith(placeCode: _place));
    }
    if (mounted) {
      await context.open(AppRoute.accountReady);
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.tr('About you'),
    showBack: false,
    bodyGap: AppSpacing.lg,
    footer: <Widget>[
      AppButton(
        label: context.tr('Go on'),
        size: AppButtonSize.large,
        expand: true,
        onPressed: _save,
      ),
      AppButton.text(
        label: context.tr('Do this later'),
        expand: true,
        onPressed: () => context.open(AppRoute.accountReady),
      ),
    ],
    children: <Widget>[
      const _PhotoButton(),
      PlaceFields(code: _place, onChanged: (String code) => setState(() => _place = code)),
      Text(
        context.tr('We use this to show the weather for your fields.'),
        style: context.text.bodyMedium,
      ),
    ],
  );
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton();

  @override
  Widget build(BuildContext context) {
    final ImageProvider? photo = watchMyPhoto(context, width: 132);
    return Center(
      child: InkWell(
        borderRadius: context.shape.card,
        onTap: () => changeMyPhoto(context),
        child: Column(
          spacing: 10,
          children: <Widget>[
            Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                color: context.scheme.primaryContainer,
                image: photo == null ? null : DecorationImage(image: photo, fit: BoxFit.cover),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(48),
                  bottomRight: Radius.circular(48),
                  topRight: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: photo == null
                  ? Icon(AppIcons.camera, size: 52, color: context.scheme.onPrimaryContainer)
                  : null,
            ),
            Text(
              context.tr(photo == null ? 'Add your photo' : 'Change photo'),
              style: context.text.titleMedium!.copyWith(color: context.colors.heading),
            ),
          ],
        ),
      ),
    );
  }
}
