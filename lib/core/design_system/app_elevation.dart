import 'package:nff_farmer_app/core/flutter_ui.dart';

/// Three levels are enough: flat with a border, raised, and floating.
abstract final class AppElevation {
  static const List<BoxShadow> flat = <BoxShadow>[];

  /// Cards that can be tapped or dragged.
  static List<BoxShadow> raised(BuildContext context) =>
      _shadow(context, y: 2, blur: 8, alpha: .07);

  /// Menus, toasts and panels above the page.
  static List<BoxShadow> floating(BuildContext context) =>
      _shadow(context, y: 8, blur: 28, alpha: .16);

  static List<BoxShadow> _shadow(
    BuildContext context, {
    required double y,
    required double blur,
    required double alpha,
  }) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    return <BoxShadow>[
      BoxShadow(
        color: (dark ? Colors.black : theme.colorScheme.onSurface).withValues(
          alpha: dark ? alpha * 2.5 : alpha,
        ),
        offset: Offset(0, y),
        blurRadius: blur,
      ),
    ];
  }
}
