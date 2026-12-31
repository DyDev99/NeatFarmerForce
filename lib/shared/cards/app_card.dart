import 'package:nff_farmer_app/core/core.dart';

/// The base surface. Every other card is built on this one.
///
/// Flat with a hairline by default. When [onTap] is set it gets a ripple and
/// a button role.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.padding = AppSpacing.card,
    this.onTap,
    this.selected = false,
    this.raised = false,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;
  final bool raised;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = context.shape.card;
    final Widget content = Padding(padding: padding, child: child);
    return Semantics(
      container: true,
      button: onTap != null,
      selected: onTap == null ? null : selected,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: raised ? AppElevation.raised(context) : AppElevation.flat,
        ),
        child: Material(
          color: selected ? context.scheme.primaryContainer : context.scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? context.scheme.primary : context.colors.border,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? content : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}
