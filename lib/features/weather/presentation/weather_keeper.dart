import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/core/dependency_injection/injector.dart';
import 'package:nff_farmer_app/core/utilities/geometry.dart';
import 'package:nff_farmer_app/features/account/presentation/cubit/account_cubit.dart';
import 'package:nff_farmer_app/features/farms/domain/farm.dart';
import 'package:nff_farmer_app/features/farms/presentation/cubit/farms_cubit.dart';
import 'package:nff_farmer_app/features/places/domain/place.dart';
import 'package:nff_farmer_app/features/places/presentation/places_cubit.dart';
import 'package:nff_farmer_app/features/settings/domain/app_settings.dart';
import 'package:nff_farmer_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';
import 'package:nff_farmer_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:nff_farmer_app/features/weather/data/weather_notices.dart';
import 'package:nff_farmer_app/features/weather/presentation/cubit/weather_cubit.dart';

/// Tells the weather which places matter: the farmer's village, then every
/// farm with a place. Looks again when one changes, the
/// app comes back or the internet does.
class WeatherKeeper extends StatefulWidget {
  const WeatherKeeper({required this.child, super.key});

  final Widget child;

  @override
  State<WeatherKeeper> createState() => _WeatherKeeperState();
}

class _WeatherKeeperState extends State<WeatherKeeper> {
  late final AppLifecycleListener _life;
  List<MapPoint>? _places;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _look);
  }

  /// The message of the next day follows the forecast, the farms and the
  /// choices on the reminders page.
  void _planNotice() {
    if (locator.isRegistered<WeatherNotices>()) {
      locator<WeatherNotices>().plan(
        home: context.read<WeatherCubit>().state.main,
        settings: context.read<SettingsCubit>().state,
      );
    }
  }

  void _look() {
    if (_places != null) {
      context.read<WeatherCubit>().load();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  /// Null while farms or places still load.
  List<MapPoint>? _find(BuildContext context) {
    final FarmsState farms = context.watch<FarmsCubit>().state;
    final String home = context.watch<AccountCubit>().state?.placeCode ?? '';
    final PlaceBook? book = context.watch<PlacesCubit>().state;
    if (farms.status != LoadStatus.ready || (home.isNotEmpty && book == null)) {
      return null;
    }
    final List<MapPoint>? area = book?.areaOf(home);
    return <MapPoint>[if (area != null) centerOf(area), for (final Farm f in farms.farms) ?f.place];
  }

  @override
  Widget build(BuildContext context) {
    final List<MapPoint>? places = _find(context);
    if (places != null && !listEquals(places, _places)) {
      _places = places;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          this.context.read<WeatherCubit>().show(places);
          _planNotice();
        }
      });
    }
    return MultiBlocListener(
      listeners: <BlocListener<Object?, Object?>>[
        BlocListener<SyncCubit, SyncState>(
          listenWhen: (SyncState a, SyncState b) => !a.online && b.online,
          listener: (_, _) => _look(),
        ),
        BlocListener<WeatherCubit, WeatherState>(
          listenWhen: (WeatherState a, WeatherState b) => a.reports != b.reports,
          listener: (_, _) => _planNotice(),
        ),
        BlocListener<SettingsCubit, AppSettings>(
          listenWhen: (AppSettings a, AppSettings b) =>
              a.reminderTime != b.reminderTime ||
              a.language != b.language ||
              a.reminders.contains(ReminderKind.weather) !=
                  b.reminders.contains(ReminderKind.weather),
          listener: (_, _) => _planNotice(),
        ),
      ],
      child: widget.child,
    );
  }
}
