import 'package:nff_farmer_app/core/core.dart';

/// One choice in a dropdown, radio group, filter or segmented control.
@immutable
class AppOption<T> {
  const AppOption({required this.value, required this.label, this.description, this.icon});

  final T value;
  final String label;
  final String? description;
  final IconData? icon;
}
