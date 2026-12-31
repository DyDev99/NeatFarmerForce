import 'package:nff_farmer_app/core/flutter_ui.dart';

/// The raw colors of one theme.
///
/// Widgets never read a palette directly. They read [ColorScheme] or
/// `AppColors`, which the theme builds from it.
@immutable
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.heading,
    required this.selected,
    required this.onSelected,
    required this.quiet,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textMuted,
  });

  final Color primary;
  final Color onPrimary;

  /// Titles and labels.
  final Color heading;

  /// Fill of a chosen item.
  final Color selected;
  final Color onSelected;

  /// Fill of a second button.
  final Color quiet;

  /// Used rarely: the voice button and one point of emphasis on a page.
  final Color accent;
  final Color onAccent;

  final Color background;
  final Color surface;

  /// Cards.
  final Color surfaceMuted;

  /// Lines between rows. Decorative only.
  final Color border;

  /// Outlines of controls. At least 3:1 against [surface].
  final Color borderStrong;

  final Color text;
  final Color textMuted;
}
