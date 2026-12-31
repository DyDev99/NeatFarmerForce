import 'package:nff_farmer_app/core/core.dart';

/// A hairline, with an optional word in the middle.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.label, this.space = AppSpacing.md});

  final String? label;

  /// Height of the whole divider, line included.
  final double space;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return Divider(height: space);
    }
    return Row(
      children: <Widget>[
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(label!, style: context.text.bodySmall),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
