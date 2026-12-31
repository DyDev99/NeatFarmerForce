import 'package:nff_farmer_app/core/core.dart';

/// Extra help behind an info icon. It opens on tap, because phones have no
/// hover. Never put something people must know in here.
class AppInfoTooltip extends StatelessWidget {
  const AppInfoTooltip({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: message,
    triggerMode: TooltipTriggerMode.tap,
    showDuration: const Duration(seconds: 5),
    child: SizedBox.square(
      dimension: AppSpacing.touch,
      child: Icon(AppIcons.info, size: 20, color: context.colors.textMuted),
    ),
  );
}
