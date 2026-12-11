# Fix: Content clashes with status bar on app-bar-less screens

- **Link**: https://flutterpro.design/details/md/progressive-fade
- **Needs new dependency**: none

## Why

Activities list has no `appBar`; scrolling content draws under the clock unless faded.

## Where

```dart
// lib/features/activities/activities_list_screen.dart:60
return Scaffold(
  body: RefreshIndicator(
```

No top `ShaderMask` / progressive fade.

Also check `dashboard_screen`, `goals_screen` if they omit app bars.

## The fix

Per article, wrap scroll body in top gradient `ShaderMask` or shared `ProgressiveStatusBarFade` widget using `LinearGradient` from opaque scaffold color to transparent.

## Steps

1. Add `lib/core/widgets/progressive_status_bar_fade.dart` per article shader.
2. Wrap `RefreshIndicator` child in `activities_list_screen.dart`.
3. Apply to other no-appBar scroll scaffolds as needed.

## Check it

`grep -i "ShaderMask\|progressive" lib/features/activities/activities_list_screen.dart` → match after wrap.

## Don't touch

- Screens with `CadenceAppBar` (already inset).

## STOP if

- `SliverPersistentHeader` pinned title conflicts — fade only on list slivers below header.

## When you're done

Scrolling activities under status bar soft-fades instead of hard collision.