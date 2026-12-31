# Architecture

Each feature is a folder that can be read, tested and removed alone.

```
features/farms/
  domain/         Farm, Crop, LandKind, FarmsRepository (an interface)
  data/           sample data, mock repository
  data/local/     Drift tables, DAO, local repository
  presentation/   cubit/, pages/, widgets/
  farms_module.dart   registers all of it in GetIt
```

## Who may import whom

| Layer | May import |
|---|---|
| `domain` | Dart, Equatable, other `domain` files |
| `data` | its own `domain`, `core/database` |
| `presentation` | `domain`, `shared`, `core`, cubits of other features |
| `shared` | `core` only. Never a feature |
| `app` | everything. The only place that knows all pages |

Pages never touch a repository or a DAO. They read a cubit.

One exception: `core/database/app_database.dart` lists the tables of the features, because Drift needs one class for one database.

## How one record reaches every page

```
RecordDetailsPage > RecordFormCubit.save() > RecordsRepository.add()
        |                                            |
        |                      the repository's stream emits the new list
        v                                            v
   SavedPage                 DiaryCubit > farm page, Money, Analysis, Costs
```

Repositories give **streams**. A page that shows records changes by itself. The mock repository behaves the same way through `MockStore`, so pages do not change when SQLite replaces it.

## State

| Use | For |
|---|---|
| `setState` | one widget, such as a chosen month |
| Cubit | most state: `FarmsCubit`, `DiaryCubit`, `BorderCubit`, `SettingsCubit` |
| Bloc | a flow with named events and an order: `SignInBloc` |

Cubits that many pages read are created once in `app/app.dart`. Form cubits live as long as their page.

## Sample data or SQLite

`configureDependencies(mode: ...)` chooses for the whole app:

| | `DataMode.mock` | `DataMode.local` |
|---|---|---|
| Farms, records, account, settings | in memory | SQLite |
| Jobs for today | samples | SQLite, empty until something creates jobs |
| Weather, last season | samples | samples (weather), none (last season) |
| Clock | stops at 6 January 2027, 6:30 | the real time |

Google sign in is chosen apart, in `main.dart`: Firebase on phones, a sample person elsewhere.

## Database

| Table | Keeps |
|---|---|
| `FarmRows` | a farm |
| `BorderPointRows` | the corners of a border, in order |
| `RecordRows` | work, costs and sales |
| `JobRows` | jobs for a day |
| `SettingsRows` | settings and account, as key and value |

Enums are stored by name. Do not rename an enum value without a migration.

## Routes

`AppRoute` is an enum. Pages open with `context.open(AppRoute.farm, arguments: farm.id)`. `app_router.dart` turns the route into a page.

## The map

`FarmMap` shows Google's satellite map, and `MapPoint` is a latitude and a longitude. The app draws borders, pins and buttons on top; `MapView` puts them where Google does. Areas and lengths are worked out on the phone, in `core/utilities/geometry.dart`.

`main.dart` chooses the source. iOS uses `MapSource.google` and real GPS. Tests, Android and the web use `MapSource.picture`, a sample picture, and `SampleLocation`.

The iOS key is `IOS_MAP_KEY` in `environments/dev/.env.dev`. `ios/Flutter/*.xcconfig` reads that file, `Info.plist` hands the key to `AppDelegate`. A map that stays blank with only the Google logo means that Google refused the key: turn on **Maps SDK for iOS** and billing in the Google Cloud console, and check the limits of the key.

A new border opens at the farmer's home. The buttons under the map go to a province, district or commune. Their bounds are in `assets/geo/kh_geo_bounds_v1.json`: Cambodia Subnational Administrative Boundaries, MLMUPC revised by WFP, CC BY-IGO; gaps from © OpenStreetMap contributors, ODbL 1.0.

`keepFarms` in `main.dart` saves farms and borders on the phone while the other pages still use sample data.
