import 'dart:ui' show PathMetric;

import 'package:nff_farmer_app/core/core.dart';

/// An empty place that waits for something new.
class DashedButton extends StatelessWidget {
  const DashedButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashPainter(color: context.scheme.primary, radius: context.shape.control),
    child: Material(
      color: selected ? context.scheme.primaryContainer : Colors.transparent,
      borderRadius: context.shape.control,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: <Widget>[
              Icon(icon, color: context.colors.heading),
              Flexible(
                child: Text(
                  label,
                  style: context.text.titleMedium!.copyWith(color: context.colors.heading),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.color, required this.radius});

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Path edge = Path()..addRRect(radius.toRRect(Offset.zero & size).deflate(1));
    final Paint pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final PathMetric line in edge.computeMetrics()) {
      for (double at = 0; at < line.length; at += 10) {
        canvas.drawPath(line.extractPath(at, at + 6), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color || old.radius != radius;
}
