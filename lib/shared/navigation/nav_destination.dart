import 'package:nff_farmer_app/core/core.dart';

/// One place in the main navigation. The bottom bar, the rail and the drawer
/// all read the same list.
@immutable
class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;

  Widget buildIcon(BuildContext context, {required bool selected}) => Badge(
    isLabelVisible: badgeCount > 0,
    backgroundColor: context.scheme.error,
    textColor: context.scheme.onError,
    label: Text(badgeCount > 99 ? '99+' : '$badgeCount'),
    child: Icon(selected ? selectedIcon : icon),
  );
}
