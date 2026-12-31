import 'package:nff_farmer_app/core/design_system/design_system.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';
import 'package:nff_farmer_app/core/theme/app_component_themes.dart';

/// Builds [ThemeData] from an [AppLook].
abstract final class AppTheme {
  /// [tallLetters] adds room between lines for Khmer.
  static ThemeData of(AppLook look, {bool tallLetters = false}) {
    final AppPalette p = look.palette;
    final Brightness brightness = look.brightness;
    final AppColors colors = AppColors.fromPalette(p, brightness);
    final AppShape shape = AppShape.leaf;
    final TextTheme text = AppTypography.textTheme(
      fontFamily: AppFont.family,
      text: p.text,
      muted: p.textMuted,
      heading: p.heading,
      extraHeight: tallLetters ? .15 : 0,
    );
    final ToneColors danger = colors.tone(AppTone.danger);

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.selected,
      onPrimaryContainer: p.onSelected,
      secondary: p.primary,
      onSecondary: p.onPrimary,
      secondaryContainer: p.selected,
      onSecondaryContainer: p.onSelected,
      tertiary: p.accent,
      onTertiary: p.onAccent,
      error: danger.solid,
      onError: danger.onSolid,
      errorContainer: danger.soft,
      onErrorContainer: danger.onSoft,
      surface: p.surface,
      onSurface: p.text,
      onSurfaceVariant: p.textMuted,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surfaceMuted,
      surfaceContainerHigh: p.surface,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.borderStrong,
      outlineVariant: p.border,
      inverseSurface: p.text,
      onInverseSurface: p.surface,
      surfaceTint: Colors.transparent,
    );

    return AppComponentThemes(scheme: scheme, text: text, shape: shape, colors: colors).applyTo(
      ThemeData(
        useMaterial3: true,
        brightness: brightness,
        colorScheme: scheme,
        scaffoldBackgroundColor: p.background,
        fontFamily: AppFont.family,
        textTheme: text,
        extensions: <ThemeExtension<Object?>>[colors, shape],
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
