# Neat FarmerForce: the farmer app

The NFF farmer design as a real Flutter app: accounts, farms, field borders on a map, daily work, weather, money, analysis, profile and settings. English, Khmer and Chinese.

![Every day](docs/screenshots/02_every_day.png)

A phone starts empty and keeps the farmer's own data. Everything works without internet, and syncs later. The home page shows first which farm needs the farmer most.

## Run it

You need Flutter **3.47 or newer** (made with 3.50.4). For iPhone you also need a Mac with Xcode.

```bash
flutter pub get
flutter run
```

If the Android or iOS build complains about a missing file, let Flutter add it. This does not change files that are already there:

```bash
flutter create . --platforms=android,ios --org com.neatfarmerforce --project-name nff_farmer_app
```

| To do this | Run |
|---|---|
| Run in a browser | `flutter create . --platforms=web`, then `flutter run -d chrome` |
| Run all tests | `flutter test` |
| Check the code | `flutter analyze` |
| Rebuild the database code after a table change | `dart run build_runner build` |
| Test the rules of the server | `cd supabase/tests && npm install && npm test` |
| Check the Google sign in files | `dart run tool/google_setup.dart` |

**To sign in:** use Google, or look around first without an account. Signing in with a phone number is hidden until real text messages are sent: see `lib/features/account/domain/sign_in_ways.dart`.

## Private files you must add

Keys and Firebase files are not in git. After cloning, before the first build:

1. Copy `environments/.env.example` to `environments/dev/.env.dev` and fill in your Google Maps keys, and the address and public key of your Supabase project.
2. Download `google-services.json` and `GoogleService-Info.plist` from your Firebase project, then run:

   ```bash
   dart run tool/google_setup.dart path/to/google-services.json path/to/GoogleService-Info.plist
   ```

3. Set up the server: [docs/OFFLINE_SYNC.md](docs/OFFLINE_SYNC.md#set-up-a-project). Without it the app works, but farms stay on one phone.

[docs/GOOGLE_SIGN_IN.md](docs/GOOGLE_SIGN_IN.md) explains how to get the Firebase files.

## What is inside

| | |
|---|---|
| State | Cubit for most pages, Bloc for signing in |
| Storage | Drift on SQLite, synced with Supabase; photos at Cloudinary; sample repositories for tests and the browser |
| Dependency injection | GetIt, one module for each feature |
| Design | Material 3, light, dark and strong sun, three letter sizes |
| Languages | English, Khmer and Chinese |

```
lib/
  app/        start, routes, the four tabs
  core/       colors, type, theme, language, database, GetIt
  shared/     components without business rules
  features/   account, places, farms, records, home, weather, money, photos, sync, settings, showcase
test/         logic, storage, every page, the main flows
docs/         guides and screenshots
supabase/     tables and rules of the server, their tests, a set-up tool
android/ ios/ app id com.neatfarmerforce.nff, NFF icon
```

Guides: [Architecture](docs/ARCHITECTURE.md) · [Offline and sync](docs/OFFLINE_SYNC.md) · [Components](docs/COMPONENT_GUIDE.md) · [Design system](docs/DESIGN_SYSTEM.md) · [Development](docs/DEVELOPMENT_GUIDE.md) · [Google sign in](docs/GOOGLE_SIGN_IN.md)

To see every component: **Profile > Settings > "See the UI kit"** at the bottom.

## Real data and sample data

On Android and iOS the app starts empty and keeps farms, borders, records, account and settings on the phone, in SQLite. In a browser and in tests it shows invented sample data. `lib/main.dart` chooses with `DataMode.local` or `DataMode.mock`.
