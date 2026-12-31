import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/feedback/tone_icon.dart';

/// A message that stays on the page.
class AppBanner extends StatelessWidget {
  const AppBanner({
    required this.message,
    super.key,
    this.title,
    this.tone = AppTone.info,
    this.actionLabel,
    this.onAction,
    this.onClose,
  });

  final String? title;
  final String message;
  final AppTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = context.tone(tone);
    final TextStyle body = context.text.bodyMedium!.copyWith(color: colors.onSoft);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(color: colors.soft, borderRadius: context.shape.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Icon(tone.icon, color: colors.onSoft, size: 22),
          ),
          const Gap.sm(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (title != null)
                    Text(title!, style: context.text.titleSmall!.copyWith(color: colors.onSoft)),
                  Text(message, style: body),
                  if (actionLabel != null)
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.onSoft,
                        padding: EdgeInsets.zero,
                        textStyle: context.text.titleSmall!.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      child: Text(actionLabel!),
                    ),
                ],
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              tooltip: 'Close',
              color: colors.onSoft,
              icon: const Icon(AppIcons.close, size: 20),
            ),
        ],
      ),
    );
  }
}
