import 'package:nff_farmer_app/core/design_system/design_system.dart';
import 'package:nff_farmer_app/core/flutter_ui.dart';

/// Styles for Material's own widgets, so a plain [TextField] or [Dialog]
/// already looks like the rest of the kit.
class AppComponentThemes {
  const AppComponentThemes({
    required this.scheme,
    required this.text,
    required this.shape,
    required this.colors,
  });

  final ColorScheme scheme;
  final TextTheme text;
  final AppShape shape;
  final AppColors colors;

  ThemeData applyTo(ThemeData base) => base.copyWith(
    filledButtonTheme: FilledButtonThemeData(style: _button),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button.copyWith(
        side: WidgetStatePropertyAll<BorderSide>(BorderSide(color: scheme.primary, width: 2)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: _button),
    inputDecorationTheme: _input,
    checkboxTheme: CheckboxThemeData(
      side: BorderSide(color: scheme.outline, width: 2),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5))),
    ),
    dividerTheme: DividerThemeData(color: colors.border, thickness: 1, space: 1),
    appBarTheme: AppBarThemeData(
      backgroundColor: base.scaffoldBackgroundColor,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => text.labelSmall!.copyWith(
          color: states.contains(WidgetState.selected) ? scheme.onSurface : colors.textMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : colors.textMuted,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: shape.card),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyLarge,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      modalBackgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: shape.sheet),
      showDragHandle: true,
      dragHandleColor: colors.borderStrong,
      constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxForm),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      textStyle: text.labelMedium!.copyWith(color: scheme.onInverseSurface),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: text.bodyLarge!.copyWith(color: scheme.onInverseSurface),
    ),
  );

  ButtonStyle get _button => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll<Size>(Size(64, AppSpacing.touch)),
    padding: const WidgetStatePropertyAll<EdgeInsets>(
      EdgeInsets.symmetric(horizontal: 20, vertical: AppSpacing.sm),
    ),
    shape: WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: shape.control),
    ),
    textStyle: WidgetStatePropertyAll<TextStyle>(text.labelLarge!),
  );

  InputDecorationThemeData get _input {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: shape.control,
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: AppSpacing.field,
      hintStyle: text.bodyLarge!.copyWith(color: colors.textMuted),
      helperStyle: text.bodySmall,
      helperMaxLines: 3,
      errorStyle: text.bodySmall!.copyWith(color: scheme.error),
      errorMaxLines: 3,
      prefixIconColor: colors.textMuted,
      suffixIconColor: colors.textMuted,
      border: border(scheme.primary, 2),
      enabledBorder: border(scheme.primary, 2),
      focusedBorder: border(scheme.primary, 3),
      errorBorder: border(scheme.error, 2),
      focusedErrorBorder: border(scheme.error, 3),
      disabledBorder: border(colors.border),
    );
  }
}
