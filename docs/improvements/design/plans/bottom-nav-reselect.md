# Fix: Re-tapping a tab does not scroll to top

- **Link**: https://flutterpro.design/details/md/bottom-nav-reselect
- **Needs new dependency**: none

## Why

Tapping the active bottom tab should scroll that tab's primary list to top.

## Where

```dart
// lib/core/widgets/cadence_bottom_nav.dart:24-28
onDestinationSelected: (index) {
  navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );
},
```

`go_router` branch reset does not scroll nested `ScrollController`s.

## The fix

Per article: register a `ScrollController` or callback per tab (Dashboard, Activities, Goals, Settings). On `index == navigationShell.currentIndex`, call `primaryController.animateTo(0, ...)`.

Options:

1. **InheritedWidget / provider** holding per-tab scroll controllers owned by each screen.
2. **GlobalKey** on scrollables (heavier).

Expose `scrollToTop()` from each root tab screen via a small `TabScrollRegistry` provider.

## Steps

1. Create `TabScrollRegistry` with four nullable `VoidCallback scrollToTop` slots.
2. Each tab root (`dashboard_screen`, `activities_list_screen`, `goals_screen`, `settings_screen`) registers on init, unregisters on dispose.
3. In `onDestinationSelected`, if `index == currentIndex`, invoke registry callback for that index.
4. Else keep existing `goBranch`.

## Check it

Manual: scroll Activities down, tap Activities tab → top.

## Don't touch

- Detail routes pushed on top of tabs.

## STOP if

- Shell structure changes to non-indexed branches — map branch id to callback.

## When you're done

Re-selecting the current tab scrolls its main list to the top.