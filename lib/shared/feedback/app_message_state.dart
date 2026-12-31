import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_button.dart';

/// Shared layout of the empty and the error state.
///
/// Use [AppEmptyState] or [AppErrorState] in screens.
class AppMessageState extends StatelessWidget {
  const AppMessageState({
    required this.icon,
    required this.tone,
    required this.title,
    required this.message,
    super.key,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final AppTone tone;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = context.tone(tone);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: colors.soft, borderRadius: context.shape.control),
                child: Icon(icon, size: AppIcons.lg, color: colors.onSoft),
              ),
              const Gap.md(),
              Text(title, style: context.text.titleLarge, textAlign: TextAlign.center),
              const Gap.xs(),
              Text(message, style: context.text.bodyMedium, textAlign: TextAlign.center),
              if (actionLabel != null) ...<Widget>[
                const Gap.lg(),
                AppButton(label: actionLabel!, icon: actionIcon, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Nothing here yet. Say what will appear and offer the first step.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    required this.message,
    super.key,
    this.icon = AppIcons.empty,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => AppMessageState(
    icon: icon,
    tone: AppTone.brand,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// Something failed. Say what, and how to go on.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    this.title = 'This did not load',
    this.message = 'Check your connection, then try again.',
    this.icon = AppIcons.offline,
    this.onRetry,
  });

  final String title;
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AppMessageState(
    icon: icon,
    tone: AppTone.danger,
    title: title,
    message: message,
    actionLabel: onRetry == null ? null : 'Try again',
    actionIcon: AppIcons.refresh,
    onAction: onRetry,
  );
}
