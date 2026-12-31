import 'package:nff_farmer_app/core/core.dart';

/// The page header: a title, an optional line under it, and actions.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    required this.title,
    super.key,
    this.subtitle,
    this.actions = const <Widget>[],
    this.leading,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;

  static const double _height = 64;

  @override
  Size get preferredSize => Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final bool canGoBack = leading != null || (ModalRoute.canPopOf(context) ?? false);
    return AppBar(
      toolbarHeight: _height,
      leading: leading,
      titleSpacing: canGoBack ? 0 : AppSpacing.md,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium,
            ),
        ],
      ),
      actions: <Widget>[...actions, const Gap.xs()],
      bottom: bottom,
    );
  }
}
