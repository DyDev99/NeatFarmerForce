import 'package:nff_farmer_app/core/flutter_ui.dart';

/// The weights the bundled font ships with.
abstract final class AppFontWeight {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}

/// Type scale mapped onto Material's [TextTheme] names.
///
/// | Token          | Size | Use                          |
/// |----------------|------|------------------------------|
/// | displaySmall   | 40   | One big number, "Saved"      |
/// | headlineMedium | 26   | Page title                   |
/// | titleLarge     | 20   | Section title, field label   |
/// | titleMedium    | 18   | Row title, job               |
/// | bodyLarge      | 18   | Reading text                 |
/// | bodyMedium     | 16   | Second line, quieter         |
/// | bodySmall      | 14   | Captions. Never smaller      |
/// | labelLarge     | 20   | Big buttons                  |
/// | labelMedium    | 16   | Chips, small buttons         |
/// | labelSmall     | 14   | Badges, navigation           |
abstract final class AppTypography {
  static TextTheme textTheme({
    required String fontFamily,
    required Color text,
    required Color muted,
    required Color heading,
    double extraHeight = 0,
  }) {
    TextStyle style(
      double size,
      double height, {
      FontWeight weight = AppFontWeight.regular,
      Color? color,
    }) => TextStyle(
      fontFamily: fontFamily,
      // Kantumruy Pro has no Chinese letters. Phones bring their own.
      fontFamilyFallback: const <String>['Noto Sans SC', 'PingFang SC'],
      fontSize: size,
      height: height + extraHeight,
      fontWeight: weight,
      color: color ?? text,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    );

    const FontWeight strong = AppFontWeight.semibold;
    return TextTheme(
      displayLarge: style(48, 1.15, weight: strong, color: heading),
      displayMedium: style(44, 1.15, weight: strong, color: heading),
      displaySmall: style(40, 1.2, weight: strong, color: heading),
      headlineLarge: style(32, 1.2, weight: strong, color: heading),
      headlineMedium: style(26, 1.25, weight: strong, color: heading),
      headlineSmall: style(22, 1.3, weight: strong, color: heading),
      titleLarge: style(20, 1.3, weight: strong, color: heading),
      titleMedium: style(18, 1.3, weight: strong),
      titleSmall: style(16, 1.35, weight: strong),
      bodyLarge: style(18, 1.4),
      bodyMedium: style(16, 1.35, color: muted),
      bodySmall: style(14, 1.35, color: muted),
      labelLarge: style(20, 1.25, weight: strong),
      labelMedium: style(16, 1.3, weight: strong),
      labelSmall: style(14, 1.2, weight: AppFontWeight.medium),
    );
  }
}
