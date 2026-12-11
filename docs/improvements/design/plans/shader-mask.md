# Fix: Horizontal filter rows do not hint scrollability

- **Link**: https://flutterpro.design/details/md/shader-mask
- **Needs new dependency**: none

## Why

Zone and sport filter rows on Activities may not look scrollable when chips fill the width.

## Where

```dart
// lib/features/activities/activities_list_screen.dart:210-227
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
```

Duplicate at lines 230-250.

## The fix

Wrap horizontal scroll view with `ShaderMask` + `LinearGradient` per article (fade on trailing edge). Reuse one private widget `_FadingHorizontalScroll({required Widget child})`.

## Steps

1. Add `_FadingHorizontalScroll` in `activities_list_screen.dart` (or core widget).
2. Wrap both filter `SingleChildScrollView`s.
3. Verify RTL if app supports — mirror gradient per article.

## Check it

`grep "ShaderMask" lib/features/activities/activities_list_screen.dart` → ≥ 1.

## Don't touch

- Vertical main list.

## STOP if

- Header height delegate clips mask — adjust padding not extent.

## When you're done

Activities filters show a soft fade on the right edge when more chips exist off-screen.