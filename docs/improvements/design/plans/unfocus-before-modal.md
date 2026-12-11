# Fix: Keyboard returns after closing pickers

- **Link**: https://flutterpro.design/details/md/unfocus-before-modal
- **Needs new dependency**: none

## Why

Opening date pickers or bottom sheets while a field is focused resurrects the keyboard on close.

## Where

- `lib/features/goals/create_goal_screen.dart` — `showDatePicker` at ~89, ~115; form fields on same flow
- `lib/features/settings/settings_screen.dart` — `showModalBottomSheet` with potential focus elsewhere
- `lib/core/utils/mediapicker.dart`, `number_picker.dart`, `training_calendar.dart`

## The fix

Before every modal opener:

```dart
FocusManager.instance.primaryFocus?.unfocus();
```

Then `await showDatePicker(...)` / `showModalBottomSheet(...)`.

Do not use `FocusScope.of(context).unfocus()` for this pattern.

## Steps

1. Add unfocus line before each `showDatePicker` in `create_goal_screen.dart`.
2. Add to `settings_screen.dart` sheet helpers.
3. Add to `mediapicker`, `number_picker`, `insufficient_credits` sheet.

## Check it

`grep "FocusManager.instance" lib/features/goals/create_goal_screen.dart` → ≥ 2.

## Don't touch

- `main.dart` root tap unfocus (different use case).

## STOP if

- Sheet opened from field `onTap` — unfocus still required before await.

## When you're done

Pick start date on create goal; keyboard stays dismissed after picker closes.