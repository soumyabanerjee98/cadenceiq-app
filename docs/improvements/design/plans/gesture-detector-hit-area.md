# Fix: Taps miss padding on tappable rows

- **Link**: https://flutterpro.design/details/md/gesture-detector-hit-area
- **Needs new dependency**: none

## Why

Rows with icon + text need the full row to accept taps.

## Where

```dart
// lib/features/dashboard/dashboard_screen.dart:171
GestureDetector(
  onTap: () => context.push(RoutePaths.profile),
```

```dart
// lib/core/widgets/warning_card.dart:65
GestureDetector(
  onTap: action,
```

```dart
// lib/core/utils/app_animations.dart:65 — onTapDown only
GestureDetector(
```

```dart
// lib/main.dart:38 — root unfocus tap
GestureDetector(
  onTap: () => FocusScope.of(context).unfocus(),
```

## The fix

```dart
GestureDetector(
  behavior: HitTestBehavior.opaque,
  onTap: ...
```

Use `translucent` only when taps should pass through (rare).

## Steps

1. Add `behavior: HitTestBehavior.opaque` to dashboard avatar and warning card.
2. Add to `ScaleTap`/`app_animations` when `onTap` is set.
3. Root `main.dart` detector: opaque so taps on empty areas dismiss keyboard.

## Check it

`grep "HitTestBehavior.opaque" lib/features/dashboard/dashboard_screen.dart` → 1.

## Don't touch

- `InkWell` / `ListTile` (already hit-tested).

## STOP if

- Child is `Hero` only — opaque still OK.

## When you're done

Tapping padding around dashboard avatar opens profile reliably.