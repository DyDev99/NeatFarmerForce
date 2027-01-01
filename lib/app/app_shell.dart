import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/farms/presentation/pages/farms_tab.dart';
import 'package:nff_farmer_app/features/home/presentation/pages/today_tab.dart';
import 'package:nff_farmer_app/features/money/presentation/pages/money_tab.dart';
import 'package:nff_farmer_app/features/sync/presentation/widgets/sync_line.dart';
import 'package:nff_farmer_app/features/weather/presentation/pages/weather_tab.dart';
import 'package:nff_farmer_app/shared/shared.dart';

enum AppTab { today, farms, weather, money }

/// The four main tabs. They keep their place when a person comes back.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.firstTab = AppTab.today});

  final AppTab firstTab;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late AppTab _tab = widget.firstTab;
  late final Set<AppTab> _visited = <AppTab>{_tab};

  void _open(AppTab tab) => setState(() {
    _tab = tab;
    _visited.add(tab);
  });

  Widget _page(AppTab tab) => switch (tab) {
    AppTab.today => TodayTab(onOpenWeather: () => _open(AppTab.weather)),
    AppTab.farms => const FarmsTab(),
    AppTab.weather => const WeatherTab(),
    AppTab.money => const MoneyTab(),
  };

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    // The back button of Android leads to Today first.
    canPop: _tab == AppTab.today,
    onPopInvokedWithResult: (bool didPop, _) {
      if (!didPop) {
        _open(AppTab.today);
      }
    },
    child: AdaptiveShell(
      selectedIndex: _tab.index,
      onSelected: (int i) => _open(AppTab.values[i]),
      sideHeader: const Padding(padding: EdgeInsets.all(AppSpacing.xs), child: AppLogo(width: 180)),
      destinations: <NavDestination>[
        NavDestination(
          label: context.tr('Today'),
          icon: AppIcons.home,
          selectedIcon: AppIcons.homeOn,
        ),
        NavDestination(
          label: context.tr('Farms'),
          icon: AppIcons.map,
          selectedIcon: AppIcons.mapOn,
        ),
        NavDestination(
          label: context.tr('Weather'),
          icon: AppIcons.weather,
          selectedIcon: AppIcons.weatherOn,
        ),
        NavDestination(
          label: context.tr('Money'),
          icon: AppIcons.money,
          selectedIcon: AppIcons.moneyOn,
        ),
      ],
      child: Column(
        children: <Widget>[
          Expanded(
            child: IndexedStack(
              index: _tab.index,
              children: <Widget>[
                for (final AppTab tab in AppTab.values)
                  if (_visited.contains(tab)) _page(tab) else const SizedBox(),
              ],
            ),
          ),
          const SyncLine(),
        ],
      ),
    ),
  );
}
