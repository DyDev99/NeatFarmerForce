import 'package:nff_farmer_app/core/core.dart';

/// Minus, a big number, plus. Easier than a keyboard with wet hands.
class AppStepper extends StatelessWidget {
  const AppStepper({
    required this.value,
    required this.unit,
    required this.onLess,
    required this.onMore,
    super.key,
  });

  final String value;
  final String unit;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  Widget _button(BuildContext context, IconData icon, String label, VoidCallback? onPressed) =>
      IconButton.filled(
        onPressed: onPressed,
        tooltip: label,
        iconSize: 30,
        constraints: const BoxConstraints.tightFor(width: 60, height: 60),
        style: IconButton.styleFrom(
          backgroundColor: context.colors.quiet,
          foregroundColor: context.colors.heading,
          disabledBackgroundColor: context.colors.surfaceMuted,
        ),
        icon: Icon(icon),
      );

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      _button(context, AppIcons.less, context.tr('Less'), onLess),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text.rich(
            TextSpan(
              text: value,
              style: context.text.displaySmall,
              children: <InlineSpan>[
                TextSpan(text: '  $unit', style: context.text.bodyLarge!.copyWith(fontSize: 20)),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      _button(context, AppIcons.add, context.tr('More'), onMore),
    ],
  );
}
