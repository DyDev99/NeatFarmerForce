import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/navigation/nav_destination.dart';

/// Main navigation beside the page: icons only when [extended] is false,
/// icons and words when it is true. Also the content of [AppDrawer].
class AppSideNav extends StatelessWidget {
  const AppSideNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
    this.extended = true,
    this.header,
    this.footer,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Material(
    color: context.scheme.surface,
    child: SafeArea(
      right: false,
      child: SizedBox(
        width: extended ? 248 : 80,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (header != null) ...<Widget>[header!, const Gap.lg()],
              for (final (int i, NavDestination d) in destinations.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: _SideNavItem(
                    destination: d,
                    selected: i == selectedIndex,
                    extended: extended,
                    onTap: () => onSelected(i),
                  ),
                ),
              const Spacer(),
              ?footer,
            ],
          ),
        ),
      ),
    ),
  );
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = selected ? context.scheme.onPrimaryContainer : context.scheme.onSurface;
    final Widget icon = IconTheme.merge(
      data: IconThemeData(color: ink),
      child: destination.buildIcon(context, selected: selected),
    );
    final Widget item = Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? context.scheme.primaryContainer : Colors.transparent,
        borderRadius: context.shape.small,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: extended
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      children: <Widget>[
                        icon,
                        const Gap.sm(),
                        Expanded(
                          child: Text(
                            destination.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall!.copyWith(color: ink, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(child: icon),
          ),
        ),
      ),
    );
    return extended ? item : Tooltip(message: destination.label, child: item);
  }
}

/// The same navigation in a drawer, for apps with more than five places.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
    this.header,
    this.footer,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Drawer(
    width: 296,
    child: AppSideNav(
      destinations: destinations,
      selectedIndex: selectedIndex,
      header: header,
      footer: footer,
      onSelected: (int i) {
        Scaffold.maybeOf(context)?.closeDrawer();
        onSelected(i);
      },
    ),
  );
}
