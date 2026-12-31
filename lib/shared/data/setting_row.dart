import 'package:nff_farmer_app/core/core.dart';

/// A row with a picture, a name and a value. The last line of a list is
/// closed by the list itself.
class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.value,
    this.onTap,
    this.danger = false,
    this.opensPage = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;

  /// Shows an arrow.
  final bool opensPage;

  @override
  Widget build(BuildContext context) {
    final Color ink = danger ? context.scheme.error : context.scheme.onSurface;
    return Material(
      color: Colors.transparent,
      shape: Border(top: BorderSide(color: context.colors.border)),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              spacing: 14,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceMuted,
                    borderRadius: context.shape.small,
                  ),
                  child: Icon(icon, color: danger ? ink : context.colors.heading),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: context.text.titleMedium!.copyWith(color: ink)),
                      if (subtitle != null) Text(subtitle!, style: context.text.bodyMedium),
                    ],
                  ),
                ),
                if (value != null) Text(value!, style: context.text.bodyMedium),
                if (opensPage) Icon(AppIcons.chevron, color: context.colors.heading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
