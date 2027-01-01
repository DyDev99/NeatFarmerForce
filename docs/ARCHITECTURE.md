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
| Farms, records, jobs, photos, account, settings | in memory | SQLite, synced with a server |
| Weather | samples | Open-Meteo |
| Notifications | remembered only | shown by the phone |
| Last season | samples | none |
| Clock | stops at 6 January 2027, 6:30 | the real time |

Google sign in is chosen apart, in `main.dart`: Firebase on phones, a sample person elsewhere.

## Database

| Table | Keeps |
|---|---|
| `FarmRows` | a farm |
| `BorderPointRows` | the corners of a border, in order |
| `RecordRows` | work, costs and sales |
| `JobRows` | jobs that were ticked |
| `PhotoRows` | photos of work; the pictures are files |
| `AccountRows` | the people who signed in on this phone |
| `SettingsRows` | settings and profile, as key and value |
| `WeatherRows` | the last forecast and the last month outlook of each place |
| `OutboxRows` | changes that the server does not have yet |
| `SyncNotes` | how far the sync has read, and its lock |

Enums are stored by name. Do not rename an enum value without a migration.

Pages never wait for the internet. [OFFLINE_SYNC.md](OFFLINE_SYNC.md) explains the outbox, the server, photos and who wins.

## Routes

`AppRoute` is an enum. Pages open with `context.open(AppRoute.farm, arguments: farm.id)`. `app_router.dart` turns the route into a page.

## The map

`FarmMap` shows photos from above, and `MapPoint` is a latitude and a longitude. The app draws borders, pins and buttons on top; `MapView` puts them where Google does. Areas and lengths are worked out on the phone, in `core/utilities/geometry.dart`.

`main.dart` chooses the source. iOS uses `MapSource.google`, Android `MapSource.satellite`, both with real GPS. Tests and the web use `MapSource.picture`, a sample picture, and `SampleLocation`.

`MapSource.satellite` shows Esri World Imagery and needs no Google key. The open address it uses without a key is for trying the app out. Before release, make a free ArcGIS Location Platform account, read its terms, and put the key in `.env.dev` as `ESRI_KEY`; the app then uses the address for apps. Esri's name has to stay on the map.

The iOS key is `IOS_MAP_KEY` in `environments/dev/.env.dev`. `ios/Flutter/*.xcconfig` reads that file, `Info.plist` hands the key to `AppDelegate`. A map that stays blank with only the Google logo means that Google refused the key: turn on **Maps SDK for iOS** and billing in the Google Cloud console, and check the limits of the key.

**What a map shows, and where it comes from.** These never mix:

| On the map | Comes from | Look |
|---|---|---|
| A field | the corners the farmer marked, `Farm.border` | a colored area with a thick line, one color for each farm (`FieldColors`) |
| A farm without a border | `Farm.position` | only a pin |
| Province and district lines | `assets/geo/kh_geo_boundaries_v1.json`, read by `PlaceLines` | thin white dashes, no fill |

The lines are off until the farmer taps "District lines". The file is used as it is: © OpenStreetMap contributors, ODbL. It has all 25 provinces, 193 of 203 districts and only 70 communes, so communes are not drawn. `PlaceLines` keeps a border of two neighbours once, and uses fewer points from further away.

`showMapInfo` is the page behind every ⓘ. It says that the map is for farm work and not an official map. Farms of other people are private and never on the map.

A new border opens at the place of the farm, or else at the farmer's home. The buttons under the map go to a province, district or commune. Their bounds are in `assets/geo/kh_geo_bounds_v1.json`: Cambodia Subnational Administrative Boundaries, MLMUPC revised by WFP, CC BY-IGO; gaps from © OpenStreetMap contributors, ODbL 1.0.

## What a farm needs

`FarmCare` works out what each farm needs from its crop, its planting day and its diary: harvest, water, fertilizer, or a look. The home page shows the most urgent one first. The button opens the diary form, and the saved record ends the need. So does a tick in the list. All of it is worked out on the phone, also offline. The numbers of days in `farm_care.dart` need the check of an agronomist.

When 10 mm of rain or more is likely in the next 24 hours, water and fertilizer wait.

## The weather

| File in `features/weather` | Does |
|---|---|
| `domain/weather_advice.dart` | **every rule and every limit**, nothing else decides |
| `domain/weather_month.dart` | today and 30 days, in three levels |
| `domain/weather_notice.dart` | which one message to send, and when |
| `data/open_meteo_weather_repository.dart` | asks Open-Meteo, reads and saves the answer |
| `data/weather_notices.dart`, `phone_notices.dart` | plan the message, show it |
| `presentation/weather_keeper.dart` | tells `WeatherCubit` which places matter |

**Place.** A farm uses the middle of its border, or else the place the farmer set by GPS or by district. A farm without either shows the weather of the village. Places are rounded to two decimals, about one kilometre, before they are sent.

**Age.** The saved weather shows first. The app asks again after 3 hours, and for the month once a day. After 24 hours the page says "Old forecast" and every work advice becomes "We do not know".

**Time.** All hours are those of Cambodia, `AppClock.cambodia()`, whatever the phone is set to. Open-Meteo gives rain, chance of rain, gusts and ET0 for the hour *before* their time, so `parse` moves them by one hour.

**Month.** Days 1 to 7 are a forecast, 8 to 16 may change, 17 to 30 tell only wetter, drier or as usual. The far days have no numbers in the model, so a page cannot show any.

**Notifications.** One a day at most, at the time chosen under Reminders. It is planned again whenever weather, farms or settings change, and in the background.

Open-Meteo needs no key. **Its free service is for non-commercial use only**, with fewer than 10,000 questions a day. An app that earns money needs a paid plan. "Weather data by Open-Meteo.com" has to stay on the pages.

The limits in `weather_advice.dart` need the check of an agronomist.
