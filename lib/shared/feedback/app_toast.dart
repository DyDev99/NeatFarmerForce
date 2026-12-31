import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/feedback/tone_icon.dart';

/// A short message that leaves by itself.
///
/// ```dart
/// AppToast.success(context, 'Request sent');
/// AppToast.show(context, 'Request rejected', actionLabel: 'Undo', onAction: undo);
/// ```
abstract final class AppToast {
  static void success(BuildContext context, String message) =>
      show(context, message, tone: AppTone.success);

  static void error(BuildContext context, String message) =>
      show(context, message, tone: AppTone.danger);

  static void show(
    BuildContext context,
    String message, {
    AppTone tone = AppTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final ToneColors colors = tone == AppTone.neutral
        ? ToneColors(
            solid: context.scheme.inverseSurface,
            onSolid: context.scheme.onInverseSurface,
            soft: context.scheme.inverseSurface,
            onSoft: context.scheme.onInverseSurface,
          )
        : context.tone(tone);
    final bool wide = !context.windowWidth.isCompact;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: Duration(seconds: actionLabel == null ? 4 : 8),
          persist: false,
          width: wide ? 420 : null,
          backgroundColor: colors.solid,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: context.shape.card),
          content: Row(
            children: <Widget>[
              Icon(tone.icon, color: colors.onSolid, size: 22),
              const Gap.sm(),
              Expanded(
                child: Text(
                  message,
                  style: context.text.titleSmall!.copyWith(color: colors.onSolid),
                ),
              ),
            ],
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: colors.onSolid,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
  }
}
