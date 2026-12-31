import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_button.dart';

/// Asks before something that is hard to undo.
///
/// ```dart
/// final bool yes = await ConfirmDialog.show(
///   context,
///   title: 'Delete this request?',
///   message: 'You cannot get it back.',
///   confirmLabel: 'Delete request',
///   danger: true,
/// );
/// ```
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    super.key,
    this.cancelLabel = 'Cancel',
    this.danger = false,
    this.icon,
  });

  final String title;
  final String message;

  /// Name the action. "Delete request" is better than "Yes".
  final String confirmLabel;
  final String cancelLabel;
  final bool danger;
  final IconData? icon;

  /// Returns true only when the person confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
    bool danger = false,
    IconData? icon,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => ConfirmDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          danger: danger,
          icon: icon,
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = context.tone(danger ? AppTone.danger : AppTone.brand);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: AppSpacing.touch,
                    height: AppSpacing.touch,
                    decoration: BoxDecoration(
                      color: colors.soft,
                      borderRadius: context.shape.small,
                    ),
                    child: Icon(icon, color: colors.onSoft),
                  ),
                ),
                const Gap.md(),
              ],
              Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
              const Gap.xs(),
              Text(message, style: context.text.bodyLarge),
              const Gap.lg(),
              AppButton(
                label: confirmLabel,
                expand: true,
                variant: danger ? AppButtonVariant.danger : AppButtonVariant.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const Gap.xs(),
              AppButton.text(
                label: cancelLabel,
                expand: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
