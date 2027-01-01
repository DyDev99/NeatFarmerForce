# Development guide

## Add a page

1. Add a value to `AppRoute`.
2. Write the page in `features/<name>/presentation/pages/`, starting with `AppPage`.
3. Add one line in `app/app_router.dart`. The app does not compile until you do.
4. Open it with `context.open(AppRoute.yourPage)`.

`test/app/pages_test.dart` opens every route by itself. If your page needs an argument, add it to `_arguments` there.

## Add a feature

1. Make `features/<name>/` with `domain`, `data` and `presentation`.
2. Write the repository as an interface in `domain`, and a mock in `data`.
3. Write `<name>_module.dart` and add it to `_modules` in `injector.dart`.

## Add a text

Write it in English inside `context.tr('...')`. Add the Khmer line to `core/localization/strings_km.dart` and the Chinese line to `strings_zh.dart`. A missing line shows English, so nothing breaks, but a test checks that both files have the same lines.

## Change a table

1. Change the table class.
2. Raise `schemaVersion` in `app_database.dart` and add the step to `onUpgrade`.
3. Run `dart run build_runner build`.

The files that end in `.g.dart` are made by this command. Do not edit them.

## Older Flutter

Since Flutter 3.47 Material is its own package. Every file takes it from `core/flutter_ui.dart`. For an older Flutter, change the export there to `package:flutter/material.dart` and remove `material_ui` from `pubspec.yaml`. The Dart version in `pubspec.yaml` may also have to go down.

## Tests

| Folder | Tests |
|---|---|
| `test/core` | formats, land size, languages |
| `test/features` | cubits, sign in, money, land and crops |
| `test/data` | Drift on a real SQLite database in memory |
| `test/app/pages_test.dart` | every page on a phone, and in Khmer and Chinese, dark, with large letters at 320 wide |
| `test/app/flows_test.dart` | register, Google, a job, a cost, a new farm, a border, language and theme |

## Before a release

- Set your own signing key in `android/app/build.gradle.kts`. It uses the debug key now.
- Choose your team in Xcode.
