# Fix: Last list items sit under the home indicator

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/safe-area-replacement
- **Needs new dependency**: none

## Why

Scrollable screens should slide under the system bars while still leaving breathing room at the end. `SafeArea` on the whole tab body shrinks the viewport and clips items as they scroll past the bottom. Dynamic bottom padding fixes the last item without clipping.

## Where

```dart
// lib/core/widgets/cadence_bottom_nav.dart:97-98 — SafeArea wraps entire tab
return Scaffold(
  body: SafePage(child: widget.child),
```

```dart
// lib/core/widgets/safe_page.dart:22-27 — bottom SafeArea on all scroll content
return SafeArea(
  top: top,
  bottom: bottom,
  ...
```

```dart
// lib/features/settings/settings_screen.dart:72-73 — fixed bottom padding only
body: ListView(
  padding: EdgeInsets.fromLTRB(padding, 16, padding, 32),
```

Every vertical scrollable under `lib/features/` and `lib/core/widgets/` (see `essentials-checklist.md`).

## The fix

Add `lib/core/widgets/bottom_padding.dart` exactly per article (`BottomPadding` + `BottomPadding.of`).

Change `CadenceScaffold` to **not** apply bottom `SafeArea` on the tab body: use `SafePage(top: true, bottom: false, child: widget.child)` or stop using `SafePage` on the shell body and only pad the top via `SafeArea(top: true, bottom: false)`.

For each vertical scrollable:

- **Column in `SingleChildScrollView`**: add `const BottomPadding()` as last child; combine existing padding with `bottom: BottomPadding.of(context, minimum: <existing>)`.
- **`ListView` / `CustomScrollView`**: set `padding` bottom to `BottomPadding.of(context, minimum: …)`; for `SliverList` add a trailing `SliverToBoxAdapter(child: BottomPadding())`.

Keep bottom nav clearance: `minimum` should include space above `NavigationBar` when the list is the tab root (often `minimum: 16` is enough because the nav bar is outside the scroll view).

## Steps

1. Create `lib/core/widgets/bottom_padding.dart` with the article's `BottomPadding` widget.
2. In `cadence_bottom_nav.dart`, set shell body to `SafePage(top: true, bottom: false, left: true, right: true, child: widget.child)`.
3. Audit each file in essentials checklist: add `BottomPadding.of` or trailing `BottomPadding()` to every vertical scrollable.
4. Replace fixed-only bottom padding (e.g. settings `32`) with `BottomPadding.of(context, minimum: 32)`.
5. Remove redundant bottom `SafeArea` wrappers on scroll screens where they only existed for inset (e.g. `create_goal_screen` bottom bar can keep `SafeArea` on the **button bar**, not the scroll body).

## Check it

`dart analyze` exits clean.

`grep -l "BottomPadding" lib/features lib/core/widgets | wc -l` → should be ≥ 10.

`grep "SafePage" lib/core/widgets/cadence_bottom_nav.dart` → bottom should be `false`.

## Don't touch

- `Syncfusion` calendar internals in `training_calendar.dart` (only outer padding if needed).
- Web/`web/` folder (mobile scope).

## STOP if

- `CadenceScaffold` structure differs from quoted excerpt.
- A screen uses a non-scroll bottom sheet pattern that breaks after removing bottom SafeArea — fix that screen's padding only.

## When you're done

Tab lists scroll edge-to-edge under the home indicator, and the last row clears the system bar. Open Activities or Settings and scroll to the bottom to confirm.