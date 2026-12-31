import 'package:nff_farmer_app/core/core.dart';

/// A small spinner in the current icon color, or [color].
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CircularProgressIndicator(
      strokeWidth: size < 28 ? 2.5 : 3.5,
      strokeCap: StrokeCap.round,
      color: color ?? IconTheme.of(context).color ?? context.scheme.primary,
      semanticsLabel: 'Loading',
    ),
  );
}
