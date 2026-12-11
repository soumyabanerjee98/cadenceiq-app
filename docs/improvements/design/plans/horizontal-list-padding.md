# Fix: Activity filters clip before screen edge

- **Link**: https://flutterpro.design/details/md/horizontal-list-padding
- **Needs new dependency**: none

## Why

Horizontal chip rows should scroll edge-to-edge; page padding should live inside the row, not on a parent that clips the scroll.

## Where

```dart
// lib/features/activities/activities_list_screen.dart:149-151
return Container(
  ...
  padding: EdgeInsets.fromLTRB(padding, 16, padding, 12),
```

Horizontal `SingleChildScrollView`s are inside this padded container.

## The fix

Remove horizontal padding from header `Container`; pad title row and search with `Padding(horizontal: padding)` only. For each horizontal list:

```dart
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  padding: EdgeInsets.symmetric(horizontal: padding),
  child: Row(...),
)
```

## Steps

1. Refactor `ActivitiesHeaderDelegate` layout per above.
2. Verify chips scroll to physical screen edges.
3. Cross-check `shader-mask.md` fade still aligned.

## Check it

Visual: chips slide under left/right screen edges with internal padding.

## Don't touch

- `SliverPadding` on activity list cards (vertical list keeps inset).

## STOP if

- Warning card width breaks — keep horizontal padding on non-scroll sections only.

## When you're done

Sport/zone filters scroll flush to device edges like native apps.