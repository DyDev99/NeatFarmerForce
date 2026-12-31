import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/inputs/field_label.dart';

/// Opens the platform date picker and shows the chosen day.
class AppDateField extends StatelessWidget {
  const AppDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    super.key,
    this.errorText,
    this.optional = false,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? errorText;
  final bool optional;

  Future<void> _pick(BuildContext context) async {
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: value ?? firstDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (day != null) {
      onChanged(day);
    }
  }

  @override
  Widget build(BuildContext context) => _PickerField(
    label: label,
    optional: optional,
    text: value == null ? null : AppFormat.date(value!),
    hint: 'Choose a date',
    icon: AppIcons.calendar,
    errorText: errorText,
    onTap: () => _pick(context),
  );
}

/// Opens the platform time picker and shows the chosen time.
class AppTimeField extends StatelessWidget {
  const AppTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.errorText,
    this.optional = false,
  });

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;
  final String? errorText;
  final bool optional;

  Future<void> _pick(BuildContext context) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: value ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (time != null) {
      onChanged(time);
    }
  }

  @override
  Widget build(BuildContext context) => _PickerField(
    label: label,
    optional: optional,
    text: value == null ? null : AppFormat.time(value!.hour, value!.minute),
    hint: 'Choose a time',
    icon: AppIcons.time,
    errorText: errorText,
    onTap: () => _pick(context),
  );
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.optional,
    required this.text,
    required this.hint,
    required this.icon,
    required this.errorText,
    required this.onTap,
  });

  final String label;
  final bool optional;
  final String? text;
  final String hint;
  final IconData icon;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FieldLabel(
    label: label,
    optional: optional,
    child: InkWell(
      onTap: onTap,
      borderRadius: context.shape.control,
      child: InputDecorator(
        isEmpty: text == null,
        decoration: InputDecoration(
          hintText: hint,
          errorText: errorText,
          suffixIcon: Icon(icon, size: 22),
        ),
        child: text == null ? null : Text(text!, style: context.text.bodyLarge),
      ),
    ),
  );
}
