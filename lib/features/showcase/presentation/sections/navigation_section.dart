import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/showcase/presentation/widgets/demo_block.dart';
import 'package:nff_farmer_app/shared/shared.dart';

class NavigationSection extends StatefulWidget {
  const NavigationSection({super.key});

  @override
  State<NavigationSection> createState() => _NavigationSectionState();
}

class _NavigationSectionState extends State<NavigationSection> {
  int _index = 0;

  static const List<NavDestination> _places = <NavDestination>[
    NavDestination(label: 'Overview', icon: AppIcons.dashboard, selectedIcon: AppIcons.dashboardOn),
    NavDestination(
      label: 'Approvals',
      icon: AppIcons.approvals,
      selectedIcon: AppIcons.approvalsOn,
      badgeCount: 3,
    ),
    NavDestination(label: 'Profile', icon: AppIcons.profile, selectedIcon: AppIcons.profileOn),
  ];

  void _select(int i) => setState(() => _index = i);

  Widget _frame({required Widget child, double? height}) => Container(
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: context.shape.card,
      border: Border.all(color: context.colors.border),
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) => DemoList(
    children: <Widget>[
      DemoBlock(
        title: 'App bar',
        child: _frame(
          height: 64,
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: AppTopBar(
              title: 'Canal field',
              subtitle: 'Rice, day 36',
              leading: IconButton(icon: const BackButtonIcon(), tooltip: 'Back', onPressed: () {}),
              actions: <Widget>[
                AppIconButton(icon: AppIcons.edit, label: 'Edit', onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
      DemoBlock(
        title: 'Bottom bar',
        note: 'Main navigation on phones.',
        child: _frame(
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: AppBottomNav(destinations: _places, selectedIndex: _index, onSelected: _select),
          ),
        ),
      ),
      DemoBlock(
        title: 'Side menu and rail',
        note: 'The same places on wider screens.',
        child: SizedBox(
          height: 260,
          child: Row(
            children: <Widget>[
              Flexible(
                child: _frame(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: AppSideNav(
                      destinations: _places,
                      selectedIndex: _index,
                      onSelected: _select,
                    ),
                  ),
                ),
              ),
              const Gap.md(),
              _frame(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: AppSideNav(
                    destinations: _places,
                    selectedIndex: _index,
                    onSelected: _select,
                    extended: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      DemoBlock(
        title: 'Drawer',
        note: 'For apps with more than five places.',
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppButton.outlined(
            label: 'Open the drawer',
            icon: AppIcons.menu,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const _DrawerDemo(places: _places))),
          ),
        ),
      ),
      DemoBlock(
        title: 'Section header',
        child: SectionHeader(
          title: 'Farms',
          subtitle: '4 of 38',
          actionLabel: 'See all',
          onAction: () {},
        ),
      ),
    ],
  );
}

class _DrawerDemo extends StatefulWidget {
  const _DrawerDemo({required this.places});

  final List<NavDestination> places;

  @override
  State<_DrawerDemo> createState() => _DrawerDemoState();
}

class _DrawerDemoState extends State<_DrawerDemo> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: AppDrawer(
      destinations: widget.places,
      selectedIndex: _index,
      onSelected: (int i) => setState(() => _index = i),
      header: const ProfileCard(name: 'Sok Dara', role: 'Operations manager'),
      footer: AppButton.text(label: 'Sign out', icon: AppIcons.signOut, onPressed: () {}),
    ),
    appBar: AppTopBar(
      title: widget.places[_index].label,
      leading: Builder(
        builder: (BuildContext context) => IconButton(
          icon: const Icon(AppIcons.menu),
          tooltip: 'Open the menu',
          onPressed: Scaffold.of(context).openDrawer,
        ),
      ),
    ),
    body: AppEmptyState(
      icon: AppIcons.menu,
      title: 'Open the menu at the top left',
      message: 'Or swipe from the left edge.',
      actionLabel: 'Back to the UI kit',
      onAction: Navigator.of(context).pop,
    ),
  );
}
