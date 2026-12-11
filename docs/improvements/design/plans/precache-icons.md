# Fix: SVG and asset icons appear late on first paint

- **Link**: https://flutterpro.design/details/md/precache-icons
- **Needs new dependency**: none

## Why

`SvgPicture`, onboarding assets, and logos decode on first frame unless warmed during splash.

## Where

- `lib/features/onboarding/onboarding_screen.dart:59` — precaches onboarding images only
- `lib/core/widgets/cadence_app_bar.dart`, `strava_connect.dart` — `SvgPicture`
- `lib/core/assets/assets.dart`

## The fix

In `splash_screen.dart` (or onboarding bootstrap), after `context` available:

```dart
await Future.wait([
  precacheImage(AssetImage(Assets...), context),
  // For SVG: flutter_svg precache — article may use svg pictures cache
]);
```

Precache dashboard/nav icons and `CadenceLogo` asset per article.

## Steps

1. List asset paths from `Assets` class used on critical path.
2. Extend splash `precache` loop beyond onboarding pages.
3. Optional: `svg` string loader cache if article specifies.

## Check it

`grep "precache" lib/features/onboarding/splash_screen.dart` → multiple assets.

## Don't touch

- Lottie files unless slow on first show.

## STOP if

- Splash has no `context` — use first frame callback like settings `PackageInfo`.

## When you're done

First dashboard paint shows Strava/logo SVGs without pop-in.