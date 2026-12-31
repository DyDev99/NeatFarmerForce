import 'package:nff_farmer_app/core/flutter_ui.dart';

/// The 4-point spacing scale. Do not write other numbers in layouts.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Smallest comfortable touch target.
  static const double touch = 48;

  static const EdgeInsets card = EdgeInsets.all(md);
  static const EdgeInsets field = EdgeInsets.symmetric(horizontal: 20, vertical: 17);
}

/// Fixed gaps for rows and columns: `const Gap.md()`.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});
  const Gap.xxs({super.key}) : size = AppSpacing.xxs;
  const Gap.xs({super.key}) : size = AppSpacing.xs;
  const Gap.sm({super.key}) : size = AppSpacing.sm;
  const Gap.md({super.key}) : size = AppSpacing.md;
  const Gap.lg({super.key}) : size = AppSpacing.lg;
  const Gap.xl({super.key}) : size = AppSpacing.xl;

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size);
}
