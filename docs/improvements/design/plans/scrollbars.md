# Fix: No scrollbar on long lists

- **Link**: https://flutterpro.design/details/md/scrollbars
- **Needs new dependency**: none

## Why

Scrollbars orient users on long activity, goal, and settings lists (especially desktop/tablet and accessibility).

## Where

All vertical scrollables listed in `docs/improvements/design/essentials-checklist.md` — no `Scrollbar` or `MaterialScrollBehavior` override today.

Priority: `activities_list_screen.dart` (`CustomScrollView` + controller), `settings_screen.dart` `ListView`, `dashboard_screen.dart` `SingleChildScrollView`.

## The fix

Wrap each vertical scrollable:

```dart
Scrollbar(
  controller: controller, // when the list has one
  child: ListView(..., controller: controller),
)
```

When a screen owns `ScrollController`, pass the same instance to `Scrollbar` and the scroll view.

Optional app-wide: subclass `MaterialScrollBehavior` and override `buildScrollbar` to always return `Scrollbar` — only if article pattern matches; otherwise wrap per screen.

## Steps

1. Add `Scrollbar` to `ActivitiesListScreen` around `CustomScrollView` sharing `_scrollController`.
2. Repeat for `sync_activities_list.dart` and other checklist files.
3. Skip `PageView` (`create_goal_screen` calendar page) and OTP.

## Check it

`dart analyze` clean.

`grep -c "Scrollbar" lib/features/activities/activities_list_screen.dart` → ≥ 1.

## Don't touch

- Horizontal-only scroll views (filter chips).

## STOP if

- Nested scrollables cause duplicate scrollbars — wrap only the outer vertical scroller.

## When you're done

Dragging on the right shows a scrollbar on Activities, Settings, and Dashboard.