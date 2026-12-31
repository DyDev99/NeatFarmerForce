import 'package:nff_farmer_app/core/core.dart';

/// One titled example in the showcase.
class DemoBlock extends StatelessWidget {
  const DemoBlock({required this.title, required this.child, super.key, this.note});

  final String title;

  /// When to use it. One sentence.
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
        if (note != null) Text(note!, style: context.text.bodyMedium),
        const Gap.sm(),
        child,
      ],
    ),
  );
}

/// Stacks the blocks of a section.
class DemoList extends StatelessWidget {
  const DemoList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}
