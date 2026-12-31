import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class CardsSection extends StatelessWidget {
  const CardsSection({super.key});

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      const DemoBlock(
        title: 'KPI cards',
        note: 'The arrow shows the direction, the color shows if it is good news.',
        child: ResponsiveGrid(
          children: <Widget>[
            KpiCard(
              label: 'Rice collected',
              value: '222 t',
              icon: AppIcons.truck,
              trend: KpiTrend(label: '8.8%', direction: TrendDirection.up, isGood: true),
            ),
            KpiCard(
              label: 'Spending',
              value: r'$15,420',
              icon: AppIcons.money,
              trend: KpiTrend(label: '8.8%', direction: TrendDirection.down, isGood: true),
            ),
            KpiCard(
              label: 'Late deliveries',
              value: '6',
              icon: AppIcons.time,
              trend: KpiTrend(label: '2 more', direction: TrendDirection.up, isGood: false),
            ),
            KpiCard(label: 'Field staff', value: '38', caption: 'In 3 provinces'),
          ],
        ),
      ),
      DemoBlock(
        title: 'Dashboard card',
        child: DashboardCard(
          title: 'Visits today',
          subtitle: '24 planned',
          actionLabel: 'See all',
          onAction: () => AppToast.show(context, 'Opens the full list'),
          child: const AppProgress(label: 'Done', value: .75, trailing: '18 of 24'),
        ),
      ),
      DemoBlock(
        title: 'Profile cards',
        child: ResponsiveGrid(
          minItemWidth: 320,
          maxColumns: 2,
          children: <Widget>[
            ProfileCard(
              name: 'Chan Sreymom',
              role: 'Field team lead',
              detail: 'Takeo',
              badge: 'In the field',
              onCall: () => AppToast.show(context, 'Calls Chan Sreymom'),
              onMail: () => AppToast.show(context, 'Writes to Chan Sreymom'),
            ),
            const ProfileCard(
              name: 'Kim Vannak',
              role: 'Logistics',
              detail: 'Kampot',
              badge: 'On leave',
              badgeTone: AppTone.neutral,
            ),
          ],
        ),
      ),
      DemoBlock(
        title: 'Approval cards',
        child: ResponsiveGrid(
          minItemWidth: 320,
          maxColumns: 2,
          children: <Widget>[
            ApprovalCard(
              title: 'Fertilizer, 40 bags',
              requester: 'Chan Sreymom, Takeo field team',
              submitted: '12 min ago',
              icon: AppIcons.money,
              amount: r'$1,180',
              statusLabel: 'Waiting for you',
              statusTone: AppTone.warning,
              onApprove: () => AppToast.success(context, 'Request approved'),
              onReject: () => AppToast.show(context, 'Request rejected'),
            ),
            const ApprovalCard(
              title: 'Repair of the grain dryer',
              requester: 'Heng Rithy, Kampot store',
              submitted: '29 Dec 2026',
              icon: AppIcons.tool,
              amount: r'$645.50',
              statusLabel: 'Approved',
              statusTone: AppTone.success,
            ),
          ],
        ),
      ),
      const DemoBlock(title: 'Base card', child: _SelectableCards()),
    ],
  );
}

class _SelectableCards extends StatefulWidget {
  const _SelectableCards();

  @override
  State<_SelectableCards> createState() => _SelectableCardsState();
}

class _SelectableCardsState extends State<_SelectableCards> {
  int _chosen = 0;

  @override
  Widget build(BuildContext context) => ResponsiveGrid(
    children: <Widget>[
      for (final (int i, (String, String) plan) in const <(String, String)>[
        ('Dry season', 'December to April'),
        ('Wet season', 'May to November'),
      ].indexed)
        AppCard(
          selected: _chosen == i,
          onTap: () => setState(() => _chosen = i),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(plan.$1, style: context.text.titleMedium),
              Text(plan.$2, style: context.text.bodyMedium),
            ],
          ),
        ),
    ],
  );
}
