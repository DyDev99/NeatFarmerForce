import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/domain/account.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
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
  Widget build(BuildContext context) => Center(
    child: InkWell(
      borderRadius: context.shape.card,
      onTap: () => AppToast.show(context, context.tr('The camera comes in the next step')),
      child: Column(
        spacing: 10,
        children: <Widget>[
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              color: context.scheme.primaryContainer,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(48),
                bottomRight: Radius.circular(48),
                topRight: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
            ),
            child: Icon(AppIcons.camera, size: 52, color: context.scheme.onPrimaryContainer),
          ),
          Text(
            context.tr('Add your photo'),
            style: context.text.titleMedium!.copyWith(color: context.colors.heading),
          ),
        ],
      ),
    ),
  );
}
