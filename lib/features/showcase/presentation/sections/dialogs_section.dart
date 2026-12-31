import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class DialogsSection extends StatefulWidget {
  const DialogsSection({super.key});

  @override
  State<DialogsSection> createState() => _DialogsSectionState();
}

class _DialogsSectionState extends State<DialogsSection> {
  FilterValues _filters = <String, Set<String>>{
    'crop': <String>{'rice'},
  };

  static const List<FilterGroup> _groups = <FilterGroup>[
    FilterGroup(
      id: 'crop',
      label: 'Crop',
      options: <AppOption<String>>[
        AppOption<String>(value: 'rice', label: 'Rice'),
        AppOption<String>(value: 'corn', label: 'Corn'),
        AppOption<String>(value: 'banana', label: 'Bananas'),
      ],
    ),
    FilterGroup(
      id: 'state',
      label: 'State',
      options: <AppOption<String>>[
        AppOption<String>(value: 'water', label: 'Needs water'),
        AppOption<String>(value: 'ready', label: 'Ready to harvest'),
      ],
    ),
  ];

  void _apply(FilterValues values) {
    setState(() => _filters = values);
    final int count = values.values.fold<int>(0, (int n, Set<String> v) => n + v.length);
    AppToast.show(context, count == 1 ? '1 filter is on' : '$count filters are on');
  }

  Future<void> _confirm({required bool danger}) async {
    final bool yes = await ConfirmDialog.show(
      context,
      icon: danger ? AppIcons.delete : AppIcons.send,
      title: danger ? 'Delete this farm?' : 'Send the report?',
      message: danger
          ? 'Its 36 days of records are deleted too. You cannot get them back.'
          : 'Your cooperative can read it as soon as you send it.',
      confirmLabel: danger ? 'Delete farm' : 'Send report',
      danger: danger,
    );
    if (mounted) {
      AppToast.show(context, yes ? 'You confirmed' : 'Nothing changed');
    }
  }

  Future<void> _sheet() => AppBottomSheet.show<void>(
    context,
    title: 'Canal field',
    builder: (BuildContext context) => const AppListGroup(
      children: <Widget>[
        AppListTile(title: 'Crop', trailingText: 'Rice'),
        AppListTile(title: 'Size', trailingText: '0.8 hectares'),
        AppListTile(title: 'Planted', trailingText: '1 Dec 2026'),
      ],
    ),
    footer: (BuildContext context) =>
        AppButton(label: 'Record work', expand: true, onPressed: Navigator.of(context).pop),
  );

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'Confirmation dialog',
        note: 'Only for things that are hard to undo. The button names the action.',
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            AppButton.outlined(label: 'Ask first', onPressed: () => _confirm(danger: false)),
            AppButton.danger(label: 'Delete a farm', onPressed: () => _confirm(danger: true)),
          ],
        ),
      ),
      DemoBlock(
        title: 'Bottom sheet',
        note: 'Details and short tasks, without leaving the page.',
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppButton.outlined(label: 'Open a sheet', onPressed: _sheet),
        ),
      ),
      DemoBlock(
        title: 'Filter panel',
        note: 'In a sheet on phones, or on the page as here.',
        child: AppCard(
          child: FilterPanel(groups: _groups, values: _filters, onApply: _apply),
        ),
      ),
    ],
  );
}
