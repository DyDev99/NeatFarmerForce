import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/cards/app_card.dart';

/// A titled group of fields with even spacing.
///
/// With [columns] above one the fields sit side by side when there is room,
/// and stack on phones.
class FormSection extends StatelessWidget {
  const FormSection({
    required this.title,
    required this.children,
    super.key,
    this.description,
    this.columns = 1,
  });

  final String title;
  final String? description;
  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
        if (description != null) ...<Widget>[
          const Gap.xxs(),
          Text(description!, style: context.text.bodyMedium),
        ],
        const Gap.md(),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final int count = box.maxWidth < 480 ? 1 : columns;
            final double width = (box.maxWidth - (count - 1) * AppSpacing.md) / count;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: <Widget>[
                for (final Widget child in children) SizedBox(width: width, child: child),
              ],
            );
          },
        ),
      ],
    ),
  );
}
