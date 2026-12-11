# Fix: Text selection color is default Material tint

- **Link**: https://flutterpro.design/details/md/selection-color
- **Needs new dependency**: none

## Why

Selection handles and highlight in email/password fields should match CadenceIQ primary colors.

## Where

`lib/core/theme/app_theme.dart` — `ThemeData` for light/dark has no `textSelectionTheme`.

`lib/core/widgets/text_form_field.dart` — uses `TextFormField`.

## The fix

In both `AppTheme.light()` and `AppTheme.dark()`, set:

```dart
textSelectionTheme: TextSelectionThemeData(
  cursorColor: AppColors.primary,
  selectionColor: AppColors.primary.withValues(alpha: 0.3),
  selectionHandleColor: AppColors.primary,
),
```

Adjust alpha to match article/examples for dark mode contrast.

## Steps

1. Add `textSelectionTheme` to light `ThemeData`.
2. Mirror for dark with readable selection on dark surfaces.
3. Hot reload login screen, select text in email field.

## Check it

`grep "textSelectionTheme" lib/core/theme/app_theme.dart` → ≥ 2.

## Don't touch

- Cupertino fields (none primary).

## STOP if

- `AppTheme` structure differs — locate single theme builder used by `MaterialApp`.

## When you're done

Selected text in forms uses brand-colored highlight and handles.