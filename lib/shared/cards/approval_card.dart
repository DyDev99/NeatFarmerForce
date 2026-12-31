import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_button.dart';
import 'package:nff_farmer_app/shared/cards/app_card.dart';
import 'package:nff_farmer_app/shared/widgets/app_badge.dart';
import 'package:nff_farmer_app/shared/widgets/icon_tile.dart';

/// A request that waits for a decision, or shows the one that was made.
///
/// The two buttons appear only while [onApprove] and [onReject] are set.
class ApprovalCard extends StatelessWidget {
  const ApprovalCard({
    required this.title,
    required this.requester,
    required this.submitted,
    required this.icon,
    required this.statusLabel,
    required this.statusTone,
    super.key,
    this.amount,
    this.onTap,
    this.onApprove,
    this.onReject,
    this.busy = false,
  });

  final String title;
  final String requester;
  final String submitted;
  final IconData icon;
  final String statusLabel;
  final AppTone statusTone;
  final String? amount;
  final VoidCallback? onTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  /// A decision is being saved.
  final bool busy;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            IconTile(icon: icon),
            const Gap.sm(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: context.text.titleMedium),
                  Text(requester, style: context.text.bodyMedium),
                ],
              ),
            ),
            if (amount != null) ...<Widget>[
              const Gap.xs(),
              Text(amount!, style: context.text.titleMedium),
            ],
          ],
        ),
        const Gap.sm(),
        Row(
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppBadge(label: statusLabel, tone: statusTone),
              ),
            ),
            const Gap.xs(),
            Text(submitted, style: context.text.bodySmall),
          ],
        ),
        if (onApprove != null && onReject != null) ...<Widget>[
          const Gap.md(),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton.outlined(label: 'Reject', onPressed: busy ? null : onReject),
              ),
              const Gap.sm(),
              Expanded(
                child: AppButton(label: 'Approve', loading: busy, onPressed: onApprove),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}
