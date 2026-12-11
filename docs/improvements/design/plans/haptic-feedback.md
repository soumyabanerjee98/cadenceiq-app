# Fix: Taps and outcomes feel silent

- **Link**: https://flutterpro.design/details/md/haptic-feedback
- **Needs new dependency**: none

## Why

Tab changes and success/error feedback feel more responsive with light haptics.

## Where

- `lib/core/widgets/cadence_bottom_nav.dart:24` — `onDestinationSelected`
- `lib/core/utils/snackbar.dart` — success/error toasts
- `lib/core/widgets/primary_button.dart` — successful submit paths (callers)

## The fix

Per article, use `HapticFeedback.selectionClick()` on tab change, `lightImpact` on success snackbar, `mediumImpact` or `vibrate` on error — match article table.

```dart
onDestinationSelected: (index) {
  HapticFeedback.selectionClick();
  navigationShell.goBranch(...);
},
```

## Steps

1. Add haptic to `CadenceBottomNav.onDestinationSelected`.
2. Add to `AppSnackbar.show` by `status`.
3. Optional: `PrimaryButton` on press when `isLoading` false.

## Check it

`grep "HapticFeedback" lib/core/widgets/cadence_bottom_nav.dart` → ≥ 1.

## Don't touch

- Every `IconButton` (noise).

## STOP if

- Running on desktop/web — guard with `!kIsWeb` if needed.

## When you're done

Switching bottom tabs gives a light click; error snackbars vibrate subtly.