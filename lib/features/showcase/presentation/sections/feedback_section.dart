import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class FeedbackSection extends StatelessWidget {
  const FeedbackSection({super.key});

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'Short messages',
        note: 'They leave by themselves.',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            AppButton.outlined(
              label: 'Success',
              onPressed: () => AppToast.success(context, 'Work saved'),
            ),
            AppButton.outlined(
              label: 'Error',
              onPressed: () => AppToast.error(context, 'Not saved. Try again.'),
            ),
            AppButton.outlined(
              label: 'With undo',
              onPressed: () =>
                  AppToast.show(context, 'Record deleted', actionLabel: 'Undo', onAction: () {}),
            ),
          ],
        ),
      ),
      const DemoBlock(
        title: 'Banners',
        note: 'They stay until the reason is gone.',
        child: Column(
          children: <Widget>[
            AppBanner(
              tone: AppTone.warning,
              title: 'No signal',
              message: 'Your work is kept on this phone and sent later.',
            ),
            Gap.xs(),
            AppBanner(message: 'The office is closed on 7 January.'),
            Gap.xs(),
            AppBanner(tone: AppTone.success, message: '214 records are backed up.'),
            Gap.xs(),
            AppBanner(
              tone: AppTone.danger,
              title: 'Payment failed',
              message: 'The bank refused the transfer.',
              actionLabel: 'See what to do',
              onAction: _nothing,
              onClose: _nothing,
            ),
          ],
        ),
      ),
      DemoBlock(
        title: 'Notification panel',
        note: 'A dot marks new messages.',
        child: AppCard(
          padding: EdgeInsets.zero,
          child: NotificationPanel(
            onTap: (_) {},
            items: const <NotificationItem>[
              NotificationItem(
                id: '1',
                title: 'A purchase needs your approval',
                message: 'Chan Sreymom asks for 40 bags of fertilizer.',
                time: '12 min ago',
                icon: AppIcons.approvals,
                tone: AppTone.warning,
                unread: true,
              ),
              NotificationItem(
                id: '2',
                title: 'Delivery arrived',
                message: 'Truck 4 unloaded 12 tonnes at the Kampot store.',
                time: '5 h ago',
                icon: AppIcons.truck,
                tone: AppTone.brand,
              ),
            ],
          ),
        ),
      ),
      const DemoBlock(
        title: 'Loading',
        note: 'Placeholders when the shape is known, a spinner when it is not.',
        child: AppCard(
          child: Column(
            children: <Widget>[
              AppSkeletonList(rows: 2),
              AppLoadingState(message: 'Loading farms'),
            ],
          ),
        ),
      ),
      const DemoBlock(
        title: 'Empty state',
        child: AppCard(
          child: AppEmptyState(
            icon: AppIcons.field,
            title: 'No farms yet',
            message: 'Add one farm. Then this page shows its work for today.',
            actionLabel: 'Add a farm',
            onAction: _nothing,
          ),
        ),
      ),
      const DemoBlock(
        title: 'Error state',
        child: AppCard(child: AppErrorState(onRetry: _nothing)),
      ),
    ],
  );

  static void _nothing() {}
}
