import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_button.dart';

/// A section title with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSpacing.touch),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
              if (subtitle != null) Text(subtitle!, style: context.text.bodyMedium),
            ],
          ),
        ),
        if (actionLabel != null)
          AppButton.text(label: actionLabel!, size: AppButtonSize.small, onPressed: onAction),
      ],
    ),
  );
}
