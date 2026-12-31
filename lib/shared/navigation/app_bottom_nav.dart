import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/navigation/nav_destination.dart';

/// Main navigation on phones. Three to five places.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  }) : assert(destinations.length >= 2 && destinations.length <= 5, 'Use 2 to 5 destinations');

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.border)),
    ),
    child: NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      destinations: <Widget>[
        for (final NavDestination d in destinations)
          NavigationDestination(
            label: d.label,
            icon: d.buildIcon(context, selected: false),
            selectedIcon: d.buildIcon(context, selected: true),
          ),
      ],
    ),
  );
}
