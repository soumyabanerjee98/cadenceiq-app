# Fix: iOS status bar tap does not scroll Activities to top

- **Link**: https://flutterpro.design/details/md/statusbar-tap-scroll
- **Needs new dependency**: none

## Why

iOS users expect tapping the status bar to scroll the primary list to top. A custom `ScrollController` breaks that unless wired through `PrimaryScrollController`.

## Where

```dart
// lib/features/activities/activities_list_screen.dart:25,64
final ScrollController _scrollController = ScrollController();
...
CustomScrollView(
  controller: _scrollController,
```

```dart
// lib/features/activities/sync_activities_list.dart:22 — same pattern
```

## The fix

```dart
return PrimaryScrollController(
  controller: _scrollController,
  child: Scaffold(
    body: ...
    CustomScrollView(controller: _scrollController, ...),
  ),
);
```

## Steps

1. Wrap `ActivitiesListScreen` `Scaffold` in `PrimaryScrollController`.
2. Do the same for `sync_activities_list.dart`.
3. Keep `Scrollbar` controller aligned (see `scrollbars.md`).

## Check it

`grep "PrimaryScrollController" lib/features/activities/activities_list_screen.dart` → 1.

## Don't touch

- Tab shell `navigationShell` scroll positions (separate concern from bottom-nav-reselect plan).

## STOP if

- Controller ownership moves to a parent — update both Primary and child.

## When you're done

On iOS simulator, tap status bar on Activities; list jumps to top.