import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/buttons/app_button.dart';
import 'package:nff_farmer_app/shared/dialogs/app_bottom_sheet.dart';
import 'package:nff_farmer_app/shared/inputs/app_option.dart';
import 'package:nff_farmer_app/shared/widgets/app_chip.dart';

/// One group of choices in a [FilterPanel].
@immutable
class FilterGroup {
  const FilterGroup({required this.id, required this.label, required this.options});

  final String id;
  final String label;
  final List<AppOption<String>> options;
}

/// Chosen option values, by [FilterGroup.id].
typedef FilterValues = Map<String, Set<String>>;

/// Groups of chips with "Clear" and "Show results".
///
/// Use it in a sheet with [show], or put it beside a table on wide screens.
class FilterPanel extends StatefulWidget {
  const FilterPanel({required this.groups, required this.values, required this.onApply, super.key});

  final List<FilterGroup> groups;
  final FilterValues values;
  final ValueChanged<FilterValues> onApply;

  static Future<FilterValues?> show(
    BuildContext context, {
    required List<FilterGroup> groups,
    required FilterValues values,
  }) => AppBottomSheet.show<FilterValues>(
    context,
    title: 'Filter',
    builder: (BuildContext context) =>
        FilterPanel(groups: groups, values: values, onApply: Navigator.of(context).pop),
  );

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late final FilterValues _values = <String, Set<String>>{
    for (final FilterGroup g in widget.groups) g.id: <String>{...?widget.values[g.id]},
  };

  void _toggle(FilterGroup group, String value) => setState(() {
    final Set<String> chosen = _values[group.id]!;
    if (!chosen.remove(value)) {
      chosen.add(value);
    }
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (final FilterGroup group in widget.groups) ...<Widget>[
        Text(group.label, style: context.text.titleSmall),
        const Gap.xs(),
        Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            for (final AppOption<String> option in group.options)
              AppChoiceChip(
                label: option.label,
                selected: _values[group.id]!.contains(option.value),
                onSelected: (_) => _toggle(group, option.value),
              ),
          ],
        ),
        const Gap.md(),
      ],
      Row(
        children: <Widget>[
          Expanded(
            child: AppButton.text(
              label: 'Clear all',
              onPressed: () => setState(() {
                for (final Set<String> chosen in _values.values) {
                  chosen.clear();
                }
              }),
            ),
          ),
          const Gap.xs(),
          Expanded(
            flex: 2,
            child: AppButton(label: 'Show results', onPressed: () => widget.onApply(_values)),
          ),
        ],
      ),
    ],
  );
}
