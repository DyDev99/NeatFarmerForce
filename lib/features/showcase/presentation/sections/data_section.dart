import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

@immutable
class _Farm {
  const _Farm(this.name, this.farmer, this.crop, this.hectares, this.status, this.tone);

  final String name;
  final String farmer;
  final String crop;
  final double hectares;
  final String status;
  final AppTone tone;
}

class DataSection extends StatelessWidget {
  const DataSection({super.key});

  static const List<_Farm> _farms = <_Farm>[
    _Farm('Canal field', 'Chea Sophea', 'Rice', .8, 'Needs water', AppTone.warning),
    _Farm('Road field', 'Keo Pisey', 'Corn', .5, 'Growing well', AppTone.success),
    _Farm('River garden', 'Nou Samnang', 'Bananas', .3, 'Growing well', AppTone.success),
    _Farm('Hill field', 'Pich Chenda', 'Cassava', 2, 'Not visited', AppTone.neutral),
  ];

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'Data table',
        note: 'Tap a header to sort. On a phone each row becomes a card.',
        child: AppDataTable<_Farm>(
          rows: _farms,
          onRowTap: (_Farm f) => AppToast.show(context, 'Opens ${f.name}'),
          columns: <AppColumn<_Farm>>[
            AppColumn<_Farm>(
              label: 'Farm',
              flex: 3,
              cell: (_, _Farm f) => Text(f.name),
              compare: (_Farm a, _Farm b) => a.name.compareTo(b.name),
            ),
            AppColumn<_Farm>(label: 'Farmer', flex: 3, cell: (_, _Farm f) => Text(f.farmer)),
            AppColumn<_Farm>(label: 'Crop', flex: 2, cell: (_, _Farm f) => Text(f.crop)),
            AppColumn<_Farm>(
              label: 'Hectares',
              flex: 2,
              numeric: true,
              cell: (_, _Farm f) => Text(AppFormat.number(f.hectares, decimals: 1)),
              compare: (_Farm a, _Farm b) => a.hectares.compareTo(b.hectares),
            ),
            AppColumn<_Farm>(
              label: 'Status',
              flex: 3,
              cell: (_, _Farm f) => StatusIndicator(label: f.status, tone: f.tone),
            ),
          ],
        ),
      ),
      DemoBlock(
        title: 'List',
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppListGroup(
            children: <Widget>[
              AppListTile(
                leading: const AppAvatar(name: 'Chea Sophea'),
                title: 'Chea Sophea',
                subtitle: 'Takeo, 2 farms',
                showChevron: true,
                onTap: () => AppToast.show(context, 'Opens Chea Sophea'),
              ),
              const AppListTile(
                leading: IconTile(icon: AppIcons.document, tone: AppTone.info),
                title: 'December report',
                subtitle: 'PDF, 2 MB',
                trailing: AppBadge(label: 'New', tone: AppTone.brand),
              ),
              const AppListTile(title: 'Moisture', trailingText: '13.2%'),
            ],
          ),
        ),
      ),
      const DemoBlock(
        title: 'Bar chart',
        note: 'One series, starting at zero, with the value on each bar.',
        child: DashboardCard(
          title: 'Rice collected',
          subtitle: 'Tonnes for each month',
          child: SimpleBarChart(
            formatValue: AppFormat.number,
            points: <BarPoint>[
              BarPoint(label: 'Aug', value: 96),
              BarPoint(label: 'Sep', value: 128),
              BarPoint(label: 'Oct', value: 164),
              BarPoint(label: 'Nov', value: 201),
              BarPoint(label: 'Dec', value: 222, highlighted: true),
            ],
          ),
        ),
      ),
      const DemoBlock(
        title: 'Progress',
        child: AppCard(
          child: Column(
            children: <Widget>[
              AppProgress(label: 'Takeo', value: .86),
              Gap.md(),
              AppProgress(label: 'Battambang', value: .48, tone: AppTone.warning),
            ],
          ),
        ),
      ),
      const DemoBlock(
        title: 'Activity timeline',
        child: AppCard(
          child: ActivityTimeline(
            entries: <TimelineEntry>[
              TimelineEntry(
                title: 'Approved by you',
                time: '4 h ago',
                icon: AppIcons.check,
                tone: AppTone.success,
              ),
              TimelineEntry(
                title: 'Price added',
                detail: r'$645.50, two offers compared',
                time: 'Yesterday',
                icon: AppIcons.money,
                tone: AppTone.info,
              ),
              TimelineEntry(title: 'Sent by Heng Rithy', time: '29 Dec 2026', icon: AppIcons.send),
            ],
          ),
        ),
      ),
    ],
  );
}
