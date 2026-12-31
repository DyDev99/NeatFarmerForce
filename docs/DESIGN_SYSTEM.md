# Design system

All values live in `lib/core/design_system`. Components never write a color or a size by hand.

![UI kit](screenshots/08_ui_kit.png)

## Three looks

| Look | For |
|---|---|
| `AppLook.light` | every day |
| `AppLook.dark` | the evening |
| `AppLook.strongSun` | noon in the field: black on white, thick lines |

```dart
MaterialApp(theme: AppTheme.of(AppLook.light, tallLetters: false));
```

`tallLetters: true` gives Khmer more line height.

## How to read a value

```dart
context.scheme.primary          // Material colors
context.colors.heading          // colors Material does not have
context.tone(AppTone.warning)   // solid, onSolid, soft, onSoft
context.text.titleLarge         // type
context.shape.card              // the leaf corner
```

| Tone | Means |
|---|---|
| success | growing well, done |
| warning | needs you today |
| danger | an error, or something that cannot be undone |
| info | good to know |

A tone never stands alone: there is always a word or an icon with it.

## The leaf corner

Two opposite corners are round and two are nearly square. It comes from the leaf in the logo. Use `context.shape.control`, `.small` and `.card`.

## Type

Kantumruy Pro holds Latin and Khmer in one family. License: `assets/fonts/OFL.txt`. Chinese uses the font of the phone.

## For work in the field

- Main buttons are 60 high, everything else at least 48.
- Every choice has a picture and a word.
- Letters can grow to 1.6 times. Pages were tested at 320 wide with large letters.
- Movement stops when the phone asks for less movement.
