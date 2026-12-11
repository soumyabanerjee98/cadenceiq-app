# Fix: Tapping a partially visible filter chip does not scroll it into view

- **Link**: https://flutterpro.design/details/md/tab-visibility
- **Needs new dependency**: none

## Why

Custom horizontal filter chips should scroll fully on screen when selected.

## Where

`lib/features/activities/activities_list_screen.dart` — `_FilterChip` in horizontal `Row` without `Scrollable.ensureVisible`.

## The fix

Give each chip a `GlobalKey` or track `ScrollController` on horizontal scroll views. On `onTap` after `setZoneFilter` / `setSportFilter`:

```dart
Scrollable.ensureVisible(
  context,
  alignment: 0.5,
  duration: const Duration(milliseconds: 200),
  curve: Curves.easeInOut,
);
```

Wrap chip in `Builder` with key on chip container.

## Steps

1. Add `ScrollController` to each horizontal filter scroll view (two).
2. Pass controller to chips; onTap call `ensureVisible` on chip context.
3. Material `TabBar` not used — custom only.

## Check it

`grep "ensureVisible" lib/features/activities/activities_list_screen.dart` → ≥ 1.

## Don't touch

- `NavigationBar` (Material handles).

## STOP if

- Filter row rebuilt loses keys — use `ValueKey(zone)`.

## When you're done

Tap a half-visible zone chip; row scrolls to center it.