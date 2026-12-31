import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class ChoicesSection extends StatefulWidget {
  const ChoicesSection({super.key});

  @override
  State<ChoicesSection> createState() => _ChoicesSectionState();
}

class _ChoicesSectionState extends State<ChoicesSection> {
  final Set<String> _crops = <String>{'Rice', 'Corn'};
  final List<String> _filters = <String>['Takeo', 'This month'];
  String _delivery = 'truck';
  String _view = 'day';
  bool _alerts = true;

  static const List<String> _allCrops = <String>['Rice', 'Corn', 'Bananas', 'Cassava'];

  void _toggleCrop(String crop, {required bool on}) =>
      setState(() => on ? _crops.add(crop) : _crops.remove(crop));

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'Checkboxes',
        note: 'Pick any number. The first box shows a mixed state.',
        child: AppCard(
          child: Column(
            children: <Widget>[
              AppCheckbox(
                label: 'All crops',
                value: _crops.isEmpty ? false : (_crops.length == _allCrops.length ? true : null),
                onChanged: (bool on) => setState(() {
                  _crops.clear();
                  if (on) {
                    _crops.addAll(_allCrops);
                  }
                }),
              ),
              const Divider(),
              for (final String crop in _allCrops)
                AppCheckbox(
                  label: crop,
                  value: _crops.contains(crop),
                  onChanged: (bool on) => _toggleCrop(crop, on: on),
                ),
            ],
          ),
        ),
      ),
      DemoBlock(
        title: 'Radio buttons',
        note: 'Pick exactly one.',
        child: AppCard(
          child: AppRadioGroup<String>(
            value: _delivery,
            onChanged: (String v) => setState(() => _delivery = v),
            options: const <AppOption<String>>[
              AppOption<String>(
                value: 'truck',
                label: 'Collect by truck',
                description: 'We come to the field',
              ),
              AppOption<String>(
                value: 'store',
                label: 'Bring it to the store',
                description: r'Saves $4 for each tonne',
              ),
            ],
          ),
        ),
      ),
      DemoBlock(
        title: 'Switches',
        note: 'For settings that change at once.',
        child: AppCard(
          child: Column(
            children: <Widget>[
              AppSwitchTile(
                icon: AppIcons.notifications,
                label: 'Weather alerts',
                description: 'Before rain and strong wind',
                value: _alerts,
                onChanged: (bool v) => setState(() => _alerts = v),
              ),
              const AppSwitchTile(
                icon: AppIcons.lock,
                label: 'Two-step sign in',
                description: 'Your company turned this on',
                value: true,
                onChanged: null,
              ),
            ],
          ),
        ),
      ),
      DemoBlock(
        title: 'Segments',
        child: AppSegmented<String>(
          value: _view,
          onChanged: (String v) => setState(() => _view = v),
          options: const <AppOption<String>>[
            AppOption<String>(value: 'day', label: 'Day'),
            AppOption<String>(value: 'week', label: 'Week'),
            AppOption<String>(value: 'month', label: 'Month'),
          ],
        ),
      ),
      DemoBlock(
        title: 'Chips',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final String crop in _allCrops)
                  AppChoiceChip(
                    label: crop,
                    selected: _crops.contains(crop),
                    onSelected: (bool on) => _toggleCrop(crop, on: on),
                  ),
              ],
            ),
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final String filter in _filters)
                  AppInputChip(
                    label: filter,
                    onRemoved: () => setState(() => _filters.remove(filter)),
                  ),
              ],
            ),
          ],
        ),
      ),
      const DemoBlock(
        title: 'Badges and status',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                AppBadge(label: 'Draft'),
                AppBadge(label: 'New', tone: AppTone.brand),
                AppBadge(label: 'Approved', tone: AppTone.success, icon: AppIcons.check),
                AppBadge(label: 'Waiting', tone: AppTone.warning),
                AppBadge(label: 'Rejected', tone: AppTone.danger),
                AppBadge(label: 'In review', tone: AppTone.info),
                AppBadge(label: 'Late', tone: AppTone.danger, solid: true),
              ],
            ),
            Gap.md(),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                StatusIndicator(label: 'Online', tone: AppTone.success),
                StatusIndicator(label: 'Needs water', tone: AppTone.warning),
                StatusIndicator(label: 'Offline', tone: AppTone.neutral),
              ],
            ),
          ],
        ),
      ),
      const DemoBlock(
        title: 'Dividers and help',
        child: Column(
          children: <Widget>[
            AppDivider(),
            AppDivider(label: 'or'),
            Gap.xs(),
            Row(
              children: <Widget>[
                Text('Moisture'),
                AppInfoTooltip(message: 'Rice stores well below 14% moisture.'),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
