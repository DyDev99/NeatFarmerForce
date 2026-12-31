import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/shared/navigation/app_bottom_nav.dart';
import 'package:nff_farmer_app/shared/navigation/app_side_nav.dart';
import 'package:nff_farmer_app/shared/navigation/nav_destination.dart';

/// The frame of an app. A bottom bar on phones, an icon rail on tablets and
/// a full side menu on desktops, from one list of destinations.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
    super.key,
    this.sideHeader,
    this.sideFooter,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget child;

  /// Shown above the full side menu, for example a logo.
  final Widget? sideHeader;
  final Widget? sideFooter;

  @override
  Widget build(BuildContext context) {
    final AppWidth width = context.windowWidth;
    if (width.isCompact) {
      return Scaffold(
        body: child,
        bottomNavigationBar: AppBottomNav(
          destinations: destinations,
          selectedIndex: selectedIndex,
          onSelected: onSelected,
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: <Widget>[
          AppSideNav(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            extended: width.isExpanded,
            header: width.isExpanded ? sideHeader : null,
            footer: width.isExpanded ? sideFooter : null,
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
