# Fix: Full-screen calendar sheet uses dated modal motion

- **Link**: https://flutterpro.design/details/md/adaptive-sheet-route
- **Needs new dependency**: `stupid_simple_sheet` (article)

## Why

`showModalBottomSheet(isScrollControlled: true)` for training calendar should use modern adaptive sheet on iOS and appropriate route on Android.

## Where

```dart
// lib/core/widgets/training_calendar.dart:242-244
return showModalBottomSheet(
  ...
  isScrollControlled: true,
```

## The fix

Per article:

1. `flutter pub add stupid_simple_sheet`
2. Add `lib/core/navigation/adaptive_sheet_route.dart` with `WidgetX.asAdaptiveSheetRoute()`.
3. Replace calendar presentation with `Navigator.push(context, TrainingCalendarPage().asAdaptiveSheetRoute())` (or extracted widget).

Android: `StupidSimpleSheetRoute`; iOS: `StupidSimpleGlassSheetRoute` per article.

## Steps

1. Add dependency and extension.
2. Refactor `training_calendar.dart` opener from `showModalBottomSheet` to `Navigator.push` + adaptive route.
3. Add close affordance (X) per article tip for bottom modals.

## Check it

`grep "isScrollControlled" lib/core/widgets/training_calendar.dart` → 0 after migration.

## Don't touch

- Small sheets covered by `smooth-draggable-bottom-sheets.md`.

## STOP if

- Pub add fails — stop.

## When you're done

Training calendar opens as a modern full-height sheet with pull-to-dismiss on iOS.