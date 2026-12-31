import 'package:nff_farmer_app/core/design_system/app_palette.dart';
import 'package:nff_farmer_app/core/design_system/app_tone.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';

/// Semantic colors that [ColorScheme] has no slot for.
///
/// Read it with `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.surfaceMuted,
    required this.heading,
    required this.quiet,
    required this.border,
    required this.borderStrong,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.tones,
  });

  factory AppColors.fromPalette(AppPalette p, Brightness brightness) {
    final bool light = brightness == Brightness.light;
    return AppColors(
      surfaceMuted: p.surfaceMuted,
      heading: p.heading,
      quiet: p.quiet,
      border: p.border,
      borderStrong: p.borderStrong,
      textMuted: p.textMuted,
      accent: p.accent,
      onAccent: p.onAccent,
      tones: <AppTone, ToneColors>{
        AppTone.brand: ToneColors(
          solid: p.primary,
          onSolid: p.onPrimary,
          soft: p.selected,
          onSoft: p.onSelected,
        ),
        AppTone.neutral: ToneColors(
          solid: p.textMuted,
          onSolid: p.surface,
          soft: p.surfaceMuted,
          onSoft: p.text,
        ),
        ...light ? _lightStatus : _darkStatus,
      },
    );
  }

  static const Map<AppTone, ToneColors> _lightStatus = <AppTone, ToneColors>{
    AppTone.success: ToneColors(
      solid: Color(0xFF2F7605),
      onSolid: Color(0xFFFFFFFF),
      soft: Color(0xFFE3F1D6),
      onSoft: Color(0xFF245C04),
    ),
    AppTone.warning: ToneColors(
      solid: Color(0xFF7A4F2C),
      onSolid: Color(0xFFFFFFFF),
      soft: Color(0xFFF3E3BF),
      onSoft: Color(0xFF14261A),
    ),
    AppTone.danger: ToneColors(
      solid: Color(0xFFB3261E),
      onSolid: Color(0xFFFFFFFF),
      soft: Color(0xFFFBE4E1),
      onSoft: Color(0xFF8C1D18),
    ),
    AppTone.info: ToneColors(
      solid: Color(0xFF1F5F8B),
      onSolid: Color(0xFFFFFFFF),
      soft: Color(0xFFDFEDF6),
      onSoft: Color(0xFF174A6D),
    ),
  };

  static const Map<AppTone, ToneColors> _darkStatus = <AppTone, ToneColors>{
    AppTone.success: ToneColors(
      solid: Color(0xFF8FD05A),
      onSolid: Color(0xFF10240A),
      soft: Color(0xFF1E3A1A),
      onSoft: Color(0xFFC5E8A8),
    ),
    AppTone.warning: ToneColors(
      solid: Color(0xFFE6C27A),
      onSolid: Color(0xFF2A1E05),
      soft: Color(0xFF3D3016),
      onSoft: Color(0xFFF3DCA6),
    ),
    AppTone.danger: ToneColors(
      solid: Color(0xFFFFB4AB),
      onSolid: Color(0xFF45100C),
      soft: Color(0xFF4A1D1A),
      onSoft: Color(0xFFFFDAD6),
    ),
    AppTone.info: ToneColors(
      solid: Color(0xFF8EC5E8),
      onSolid: Color(0xFF0B2739),
      soft: Color(0xFF17354A),
      onSoft: Color(0xFFCBE6F8),
    ),
  };

  final Color surfaceMuted;
  final Color heading;
  final Color quiet;
  final Color border;
  final Color borderStrong;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Map<AppTone, ToneColors> tones;

  ToneColors tone(AppTone tone) => tones[tone]!;

  @override
  AppColors copyWith({
    Color? surfaceMuted,
    Color? heading,
    Color? quiet,
    Color? border,
    Color? borderStrong,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Map<AppTone, ToneColors>? tones,
  }) => AppColors(
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    heading: heading ?? this.heading,
    quiet: quiet ?? this.quiet,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    textMuted: textMuted ?? this.textMuted,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    tones: tones ?? this.tones,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) {
      return this;
    }
    return AppColors(
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      quiet: Color.lerp(quiet, other.quiet, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      tones: <AppTone, ToneColors>{
        for (final AppTone tone in AppTone.values)
          tone: ToneColors.lerp(tones[tone]!, other.tones[tone]!, t),
      },
    );
  }
}
