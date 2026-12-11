# Fix: Settings version missing build number

- **Link**: https://flutterpro.design/details/md/show-app-version
- **Needs new dependency**: none (`package_info_plus` in use)

## Why

Bug reports need version **and** build number.

## Where

```dart
// lib/features/settings/settings_screen.dart:183
subtitle: 'Version ${packageInfo?.version}',
```

`buildNumber` not shown.

## The fix

```dart
subtitle: packageInfo == null
    ? null
    : 'Version ${packageInfo!.version} (${packageInfo!.buildNumber})',
```

## Steps

1. Update `_SettingsTile` for About / version row (locate exact tile around line 183).
2. Confirm `PackageInfo.fromPlatform()` already in `initState`.

## Check it

`grep "buildNumber" lib/features/settings/settings_screen.dart` → ≥ 1.

## Don't touch

- Shorebird (not in pubspec).

## STOP if

- Version tile is commented — re-enable or add new tile in About section.

## When you're done

Settings shows `Version 1.1.0 (1)` style string.