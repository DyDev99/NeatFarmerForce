import 'package:nff_farmer_app/core/design_system/app_palette.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';

/// The three looks a farmer can choose.
enum AppLook {
  light(Brightness.light, _light),
  dark(Brightness.dark, _dark),

  /// Black on white with thick lines, for work at noon.
  strongSun(Brightness.light, _sun);

  const AppLook(this.brightness, this.palette);

  final Brightness brightness;
  final AppPalette palette;

  static const AppPalette _light = AppPalette(
    primary: Color(0xFF034B27),
    onPrimary: Color(0xFFFFFFFF),
    heading: Color(0xFF034B27),
    selected: Color(0xFFCFE8B4),
    onSelected: Color(0xFF034B27),
    quiet: Color(0xFFE6F1DA),
    accent: Color(0xFFDCB768),
    onAccent: Color(0xFF14261A),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF1F6EC),
    border: Color(0xFFD3DFCD),
    borderStrong: Color(0xFF75897B),
    text: Color(0xFF14261A),
    textMuted: Color(0xFF54665A),
  );

  static const AppPalette _dark = AppPalette(
    primary: Color(0xFF8BC65A),
    onPrimary: Color(0xFF0E1D14),
    heading: Color(0xFFCFE8B4),
    selected: Color(0xFF35573A),
    onSelected: Color(0xFFE8F1E4),
    quiet: Color(0xFF1D3527),
    accent: Color(0xFFDCB768),
    onAccent: Color(0xFF14261A),
    background: Color(0xFF0E1D14),
    surface: Color(0xFF0E1D14),
    surfaceMuted: Color(0xFF1D3527),
    border: Color(0xFF2C4536),
    borderStrong: Color(0xFF7E9385),
    text: Color(0xFFE8F1E4),
    textMuted: Color(0xFFA9BDAE),
  );

  static const AppPalette _sun = AppPalette(
    primary: Color(0xFF000000),
    onPrimary: Color(0xFFFFFFFF),
    heading: Color(0xFF000000),
    selected: Color(0xFFFFE28A),
    onSelected: Color(0xFF000000),
    quiet: Color(0xFFFFE28A),
    accent: Color(0xFFFFC933),
    onAccent: Color(0xFF000000),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFFFF3CC),
    border: Color(0xFF000000),
    borderStrong: Color(0xFF000000),
    text: Color(0xFF000000),
    textMuted: Color(0xFF262626),
  );
}

/// The bundled font. It has Latin and Khmer letters.
abstract final class AppFont {
  static const String family = 'KantumruyPro';
}
