# Fix: Small bottom sheets feel mechanical

- **Link**: https://flutterpro.design/details/md/smooth-draggable-bottom-sheets
- **Needs new dependency**: none (copy route from article into project)

## Why

Settings units picker, credits sheet, and number picker use `showModalBottomSheet` with default motion.

## Where

- `lib/features/settings/settings_screen.dart:43,214`
- `lib/core/utils/insufficient_credits.dart:10`
- `lib/core/widgets/number_picker.dart:58`
- `lib/core/utils/mediapicker.dart:94`

## The fix

Copy full `showSpringBottomSheet` + `SpringSheetRoute` + `SheetContainer` from article into `lib/core/widgets/spring_bottom_sheet.dart`.

Replace **small, non-scroll** sheets with `showSpringBottomSheet`. Content: `Column(mainAxisSize: MainAxisSize.min)`.

## Steps

1. Paste article file; wire `SheetContainer` colors to `AppColors` / theme.
2. Migrate settings bottom sheets (confirm non-scroll).
3. Migrate `insufficient_credits` and `number_picker` if content is min-sized column.
4. Leave full-screen scroll sheets for `adaptive-sheet-route.md`.

## Check it

`grep "showSpringBottomSheet" lib/features/settings/settings_screen.dart` → ≥ 1.

## Don't touch

- `training_calendar.dart` full-screen sheet.

## STOP if

- Sheet contains `ListView` — do not use spring sheet per article.

## When you're done

Settings unit picker drags closed with spring physics.