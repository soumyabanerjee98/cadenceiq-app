# Fix: Font flash on cold start

- **Link**: https://flutterpro.design/details/md/google-fonts-glitch
- **Needs new dependency**: none (`google_fonts` already in pubspec)

## Why

`Unbounded` via bundled font in theme still may use `google_fonts` paths elsewhere; any `GoogleFonts` fetch on first paint causes FOUT unless `pendingFonts` is awaited during splash.

## Where

- `pubspec.yaml` — `google_fonts: ^6.2.1`
- `lib/core/theme/app_theme.dart` — `GoogleFonts` usage if any; fontFamily `Unbounded` on TextTheme
- `lib/features/onboarding/splash_screen.dart` — startup gate before router
- `lib/main.dart` — no `pendingFonts`

## The fix

In splash (or `main` before `runApp`), after binding:

```dart
await GoogleFonts.pendingFonts([
  GoogleFonts.unbounded(fontWeight: FontWeight.w400),
  GoogleFonts.unbounded(fontWeight: FontWeight.w500),
  GoogleFonts.unbounded(fontWeight: FontWeight.w600),
  GoogleFonts.unbounded(fontWeight: FontWeight.w700),
]);
```

Include every weight/style used in `app_text_styles.dart` / `app_theme.dart`. Read article for exact list pattern.

## Steps

1. Grep `GoogleFonts` and `fontWeight` in theme files; list all variants.
2. In `splash_screen.dart` `initState` / bootstrap, await `pendingFonts` before navigating away.
3. Fresh install test: no visible font swap on dashboard.

## Check it

`grep "pendingFonts" lib/features/onboarding/splash_screen.dart` → ≥ 1.

## Don't touch

- Asset-declared `Unbounded` in pubspec if not using GoogleFonts for it.

## STOP if

- Splash does not run on returning users — also call preload in `main` before first frame.

## When you're done

First screen after install uses Unbounded immediately without swap.