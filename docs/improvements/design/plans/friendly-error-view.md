# Fix: Release builds show a grey box when a widget crashes

- **Link**: https://flutterpro.design/details/md/friendly-error-view
- **Needs new dependency**: none

## Why

A build failure should show a branded, calm message; debug builds should still expose the exception (long-press to copy per article).

## Where

```dart
// lib/main.dart:19-29 — no ErrorWidget.builder before runApp
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ...
  runApp(CadenceIQApp(router: router));
}
```

## The fix

Copy `FriendlyErrorView` from the article into `lib/core/widgets/friendly_error_view.dart` (adapt colors to `AppColors` / `Theme.of(context)`).

In `main()` after `WidgetsFlutterBinding.ensureInitialized()`:

```dart
ErrorWidget.builder = (details) => FriendlyErrorView(details: details);
```

## Steps

1. Add `friendly_error_view.dart` from article (use CadenceIQ theme colors).
2. Set `ErrorWidget.builder` in `main.dart` before `runApp`.
3. Optionally add a dev-only test route that throws in `build` to verify UI.

## Check it

`dart analyze` clean.

`grep "ErrorWidget.builder" lib/main.dart` → 1 match.

## Don't touch

- Global `FlutterError.onError` unless already present.

## STOP if

- Article widget imports conflict with `material_ui` — use `material_ui` exports consistent with the rest of the app.

## When you're done

Forced build errors show "Something went wrong" in release; long-press copies details in debug/release per article.