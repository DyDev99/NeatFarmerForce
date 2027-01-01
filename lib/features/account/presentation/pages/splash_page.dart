import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/shared/shared.dart';

/// The first picture. Goes on by itself, or at once when tapped.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const Duration stay = Duration(milliseconds: 1800);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Timer _timer = Timer(SplashPage.stay, _goOn);
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer.isActive;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _goOn() async {
    if (_left || !mounted) {
      return;
    }
    _left = true;
    final AccountCubit account = context.read<AccountCubit>();
    // Only looks on the phone, so a farmer without internet stays signed in.
    await account.ready;
    if (mounted) {
      await context.openFresh(
        account.state != null || account.isGuest ? AppRoute.home : AppRoute.chooseLanguage,
      );
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _goOn,
    child: ColoredBox(
      color: AppLook.light.palette.primary,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          SvgPicture.asset(
            'assets/pictures/splash.svg',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            excludeFromSemantics: true,
          ),
          Align(
            alignment: const Alignment(0, -.38),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AppLogo(width: 270, onDark: true),
                const Gap.lg(),
                Text(
                  'Bringing Agriculture into\nthe Digital Future.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge!.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
