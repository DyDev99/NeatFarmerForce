# Neat FarmerForce: the farmer app

The NFF farmer design as a real Flutter app: accounts, farms, field borders on a map, daily work, weather, money, analysis, profile and settings. English and Khmer.

![Every day](docs/screenshots/02_every_day.png)

It opens with **invented sample data**, so every page can be seen and used without a server.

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
| Check the Google sign in files | `dart run tool/google_setup.dart` |

**To sign in with sample data:** phone `12 345 678` and any six numbers as the code.

## Private files you must add

Keys and Firebase files are not in git. After cloning, before the first build:

1. Copy `environments/.env.example` to `environments/dev/.env.dev` and fill in your Google Maps keys.
2. Download `google-services.json` and `GoogleService-Info.plist` from your Firebase project, then run:

   ```bash
   dart run tool/google_setup.dart path/to/google-services.json path/to/GoogleService-Info.plist
   ```

[docs/GOOGLE_SIGN_IN.md](docs/GOOGLE_SIGN_IN.md) explains how to get the Firebase files.

## What is inside

| | |
|---|---|
| State | Cubit for most pages, Bloc for signing in |
| Storage | Drift on SQLite, with sample repositories first |
| Dependency injection | GetIt, one module for each feature |
| Design | Material 3, light, dark and strong sun, three letter sizes |
| Languages | English and Khmer. Chinese can be chosen but still shows English |

```
lib/
  app/        start, routes, the four tabs
  core/       colors, type, theme, language, database, GetIt
  shared/     components without business rules
  features/   account, places, farms, records, home, weather, money, settings, showcase
test/         logic, storage, every page, the main flows
docs/         guides and screenshots
android/ ios/ app id com.neatfarmerforce.nff, NFF icon
```

Guides: [Architecture](docs/ARCHITECTURE.md) · [Components](docs/COMPONENT_GUIDE.md) · [Design system](docs/DESIGN_SYSTEM.md) · [Development](docs/DEVELOPMENT_GUIDE.md) · [Google sign in](docs/GOOGLE_SIGN_IN.md)

To see every component: **Profile > Settings > "See the UI kit"** at the bottom.

## Keep data on the phone

In `lib/main.dart`:

```dart
configureDependencies(mode: DataMode.local, google: ...);
```

The app then starts empty and keeps farms, borders, records, account and settings in SQLite.
