import 'package:nff_farmer_app/core/core.dart';

/// A quiet pulsing block that holds the place of content.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.width, this.height = 16, this.radius = 6});

  const AppSkeleton.circle({required double size, super.key})
    : width = size,
      height = size,
      radius = size;

  final double? width;
  final double height;
  final double radius;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: Tween<double>(begin: 1, end: .45).animate(_pulse),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: context.colors.border,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    ),
  );
}

/// Placeholder rows for a list that is loading.
class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      children: <Widget>[
        for (int i = 0; i < rows; i++)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                AppSkeleton.circle(size: 44),
                Gap.sm(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[AppSkeleton(width: 180), Gap.xs(), AppSkeleton(height: 12)],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
