# Component guide

One import gives all of them:

```dart
import 'package:nff_farmer_app/shared/shared.dart';
```

See them live in the app: Profile > Settings > "See the UI kit".

## A page

```dart
AppPage(
  title: context.tr('Your farms'),
  subtitle: context.tr('{n} farms', {'n': 3}),
  footer: [AppButton(label: 'Save', size: AppButtonSize.large, expand: true, onPressed: save)],
  children: [...],
)
```

The title and the footer stay. The middle scrolls. `hero:` puts a photo or a panel on top.

## Made for the field

| Component | Use it for |
|---|---|
| `PictureTile` | choosing by picture |
| `OptionButton` | one of two to four short answers |
| `AppStepper` | a number without a keyboard |
| `LeafCheck` | a job that is done |
| `AgreeBox` | an agreement that is needed |
| `NoteBox` | one thing to know or to do now |
| `ValueBar` | comparing amounts |
| `SettingRow`, `SwitchRow` | profile and settings |
| `DashedButton` | adding something new |
| `PillButton`, `RoundIconButton` | on top of a map or a photo |
| `AppPicture`, `AppLogo` | pictures and logo, readable on dark |
| `HeroPhoto`, `HeroPanel`, `PlantPanel` | the top of a page |

```dart
AppStepper(
  value: '${state.amount}',
  unit: context.tr(state.kind.unitFor(state.amount)),
  onLess: state.amount > 1 ? cubit.less : null,
  onMore: cubit.more,
)
```

## General

| Group | Components |
|---|---|
| Buttons | `AppButton` (primary, secondary, outlined, text, danger; three sizes; icon, loading, disabled), `AppIconButton` |
| Inputs | `AppTextField`, `AppPasswordField`, `AppSearchField`, `AppDropdown`, `AppSearchableDropdown`, `AppDateField`, `AppTimeField`, `ThousandsFormatter`, `FormSection` |
| Choices | `AppCheckbox`, `AppRadioGroup`, `AppSwitchTile`, `AppSegmented`, `AppChoiceChip` |
| Cards | `AppCard`, `KpiCard`, `DashboardCard`, `ProfileCard`, `ApprovalCard` |
| Data | `AppDataTable`, `AppListTile`, `SimpleBarChart`, `ActivityTimeline` |
| Navigation | `AdaptiveShell`, `AppBottomNav`, `AppSideNav`, `AppTopBar`, `SectionHeader` |
| Dialogs | `ConfirmDialog`, `AppBottomSheet`, `FilterPanel` |
| Feedback | `AppToast`, `AppBanner`, `AppEmptyState`, `AppErrorState`, `NotificationPanel` |
| Loading | `AppSkeleton`, `AppSpinner`, `AppLoadingState` |
| Small | `AppAvatar`, `AppBadge`, `StatusIndicator`, `AppInfoTooltip` |

```dart
AppButton(label: 'Save', loading: state.busy, onPressed: cubit.save);

final bool yes = await ConfirmDialog.show(
  context,
  title: 'Delete this farm?',
  message: 'Its records are removed too.',
  confirmLabel: 'Delete',
  danger: true,
);

AppToast.success(context, 'Saved');
```

`AdaptiveShell` shows tabs at the bottom on phones, icons at the side on tablets, and a full menu on computers.

## Use the components in another app

Copy `lib/core`, `lib/shared` and `assets`, and import `lib/ui_kit.dart`. Remove `core/database` and `core/dependency_injection` if you do not need them.
