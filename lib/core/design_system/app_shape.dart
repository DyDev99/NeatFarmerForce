import 'package:nff_farmer_app/core/flutter_ui.dart';

/// Corner radii. Read it with `context.shape`.
@immutable
class AppShape extends ThemeExtension<AppShape> {
  const AppShape({
    required this.control,
    required this.small,
    required this.card,
    required this.sheet,
  });

  static BorderRadius _leaf(double big, double small) => BorderRadius.only(
    topLeft: Radius.circular(big),
    topRight: Radius.circular(small),
    bottomLeft: Radius.circular(small),
    bottomRight: Radius.circular(big),
  );

  /// Two large and two small corners, like a leaf.
  static final AppShape leaf = AppShape(
    control: _leaf(24, 5),
    small: _leaf(16, 4),
    card: _leaf(28, 6),
    sheet: const BorderRadius.only(topLeft: Radius.circular(48), topRight: Radius.circular(8)),
  );

  /// Buttons and fields.
  final BorderRadius control;

  /// Icon tiles, checkboxes, avatars.
  final BorderRadius small;
  final BorderRadius card;
  final BorderRadius sheet;

  @override
  AppShape copyWith({
    BorderRadius? control,
    BorderRadius? small,
    BorderRadius? card,
    BorderRadius? sheet,
  }) => AppShape(
    control: control ?? this.control,
    small: small ?? this.small,
    card: card ?? this.card,
    sheet: sheet ?? this.sheet,
  );

  @override
  AppShape lerp(AppShape? other, double t) => other == null
      ? this
      : AppShape(
          control: BorderRadius.lerp(control, other.control, t)!,
          small: BorderRadius.lerp(small, other.small, t)!,
          card: BorderRadius.lerp(card, other.card, t)!,
          sheet: BorderRadius.lerp(sheet, other.sheet, t)!,
        );
}
