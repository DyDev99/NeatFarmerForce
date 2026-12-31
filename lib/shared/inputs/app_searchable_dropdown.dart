import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/dialogs/app_bottom_sheet.dart';
import 'package:nff_farmer_app/shared/inputs/app_option.dart';
import 'package:nff_farmer_app/shared/inputs/app_search_field.dart';
import 'package:nff_farmer_app/shared/inputs/field_label.dart';

/// A field that opens a searchable list. Made for long lists on small
/// screens, where a menu would hide behind the keyboard.
class AppSearchableDropdown<T extends Object> extends FormField<T> {
  AppSearchableDropdown({
    required String label,
    required List<AppOption<T>> options,
    required ValueChanged<T> onChanged,
    super.key,
    T? value,
    String hint = 'Search and choose',
    bool optional = false,
    super.validator,
    super.enabled,
  }) : super(
         initialValue: value,
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<T> field) => _SearchableField<T>(
           field: field,
           label: label,
           options: options,
           onChanged: onChanged,
           hint: hint,
           optional: optional,
         ),
       );
}

class _SearchableField<T extends Object> extends StatelessWidget {
  const _SearchableField({
    required this.field,
    required this.label,
    required this.options,
    required this.onChanged,
    required this.hint,
    required this.optional,
  });

  final FormFieldState<T> field;
  final String label;
  final List<AppOption<T>> options;
  final ValueChanged<T> onChanged;
  final String hint;
  final bool optional;

  AppOption<T>? get _selected {
    for (final AppOption<T> option in options) {
      if (option.value == field.value) {
        return option;
      }
    }
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final T? picked = await showOptionPicker<T>(
      context,
      title: label,
      options: options,
      selected: field.value,
    );
    if (picked != null) {
      field.didChange(picked);
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppOption<T>? selected = _selected;
    return FieldLabel(
      label: label,
      optional: optional,
      child: InkWell(
        borderRadius: context.shape.control,
        onTap: field.widget.enabled ? () => _open(context) : null,
        child: InputDecorator(
          isEmpty: selected == null,
          decoration: InputDecoration(
            hintText: hint,
            errorText: field.errorText,
            enabled: field.widget.enabled,
            suffixIcon: const Icon(AppIcons.search, size: 22),
          ),
          child: selected == null
              ? null
              : Text(
                  selected.label,
                  style: context.text.bodyLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ),
    );
  }
}

/// Opens the searchable list. Null when nothing was chosen.
Future<T?> showOptionPicker<T extends Object>(
  BuildContext context, {
  required String title,
  required List<AppOption<T>> options,
  T? selected,
}) => AppBottomSheet.show<T>(
  context,
  title: title,
  scrollable: false,
  builder: (BuildContext context) => _OptionPicker<T>(options: options, selected: selected),
);

class _OptionPicker<T extends Object> extends StatefulWidget {
  const _OptionPicker({required this.options, required this.selected});

  final List<AppOption<T>> options;
  final T? selected;

  @override
  State<_OptionPicker<T>> createState() => _OptionPickerState<T>();
}

class _OptionPickerState<T extends Object> extends State<_OptionPicker<T>> {
  String _query = '';

  List<AppOption<T>> get _matches {
    final String q = _query.trim().toLowerCase();
    return widget.options
        .where((AppOption<T> o) => '${o.label} ${o.description ?? ''}'.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<AppOption<T>> matches = _matches;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .6,
      child: Column(
        children: <Widget>[
          AppSearchField(
            hint: context.tr('Search'),
            autofocus: true,
            onChanged: (String q) => setState(() => _query = q),
          ),
          const Gap.xs(),
          Expanded(
            child: matches.isEmpty
                ? Center(
                    child: Text(
                      context.tr('Nothing matches "{text}"', <String, Object>{'text': _query}),
                      style: context.text.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (BuildContext context, int i) {
                      final AppOption<T> option = matches[i];
                      final bool selected = option.value == widget.selected;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                        selected: selected,
                        leading: option.icon == null ? null : Icon(option.icon),
                        title: Text(option.label, style: context.text.bodyLarge),
                        subtitle: option.description == null ? null : Text(option.description!),
                        trailing: selected ? const Icon(AppIcons.check) : null,
                        onTap: () => Navigator.of(context).pop(option.value),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
