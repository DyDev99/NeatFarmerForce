import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/loading/app_spinner.dart';

/// How much attention a button asks for. Use one [primary] per screen.
enum AppButtonVariant { primary, secondary, outlined, text, danger }

enum AppButtonSize {
  small(40, 14),
  medium(48, 20),
  large(60, 24);

  const AppButtonSize(this.height, this.padding);

  final double height;
  final double padding;
}

/// The only text button in the kit.
///
/// ```dart
/// AppButton(label: 'Save changes', onPressed: cubit.save)
/// AppButton.outlined(label: 'Cancel', onPressed: Navigator.of(context).pop)
/// AppButton.danger(label: 'Delete', icon: AppIcons.delete, onPressed: remove)
/// ```
///
/// While [loading] is true the button keeps its width, shows a spinner and
/// ignores taps. A null [onPressed] disables it.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  const AppButton.secondary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.outlined({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.text;

  const AppButton.danger({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;

  /// Fills the available width. Usual on phones.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final ToneColors danger = context.tone(AppTone.danger);
    final ButtonStyle sizing = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(Size(expand ? double.infinity : 64, size.height)),
      padding: WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: expand ? 12 : size.padding),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(switch (size) {
        AppButtonSize.small => context.text.labelMedium!,
        AppButtonSize.medium => context.text.titleMedium!,
        AppButtonSize.large => context.text.labelLarge!,
      }),
    );
    final VoidCallback? action = loading ? null : onPressed;
    final Widget child = _ButtonContent(label: label, icon: icon, loading: loading);

    ButtonStyle filled(Color background, Color foreground) => FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: loading ? background : context.colors.surfaceMuted,
      disabledForegroundColor: loading ? foreground : context.colors.borderStrong,
    ).merge(sizing);

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: action,
        style: filled(context.scheme.primary, context.scheme.onPrimary),
        child: child,
      ),
      AppButtonVariant.secondary => FilledButton(
        onPressed: action,
        style: filled(context.colors.quiet, context.colors.heading),
        child: child,
      ),
      AppButtonVariant.danger => FilledButton(
        onPressed: action,
        style: filled(danger.solid, danger.onSolid),
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(onPressed: action, style: sizing, child: child),
      AppButtonVariant.text => TextButton(onPressed: action, style: sizing, child: child),
    };

    return Semantics(label: loading ? '$label, please wait' : null, child: button);
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({required this.label, required this.icon, required this.loading});

  final String label;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[Icon(icon, size: 24), const Gap.xs()],
        // Long words get a little smaller instead of being cut.
        Flexible(
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
        ),
      ],
    );
    if (!loading) {
      return content;
    }
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Visibility.maintain(visible: false, child: content),
        const AppSpinner(size: 20),
      ],
    );
  }
}
