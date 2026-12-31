import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_button.dart';
import 'package:nff_farmer_app/shared/cards/app_card.dart';

/// A titled card that holds a chart, a list or anything else.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    required this.title,
    required this.child,
    super.key,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
                  if (subtitle != null) Text(subtitle!, style: context.text.bodyMedium),
                ],
              ),
            ),
            if (actionLabel != null)
              AppButton.text(label: actionLabel!, size: AppButtonSize.small, onPressed: onAction),
          ],
        ),
        const Gap.md(),
        child,
      ],
    ),
  );
}
