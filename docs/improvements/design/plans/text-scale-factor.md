# Fix: Large accessibility text breaks layouts

- **Link**: https://flutterpro.design/details/md/text-scale-factor
- **Needs new dependency**: none

## Why

Cap or clamp text scale so training cards and metrics do not overflow at 200% system text.

## Where

```dart
// lib/main.dart:51-58
return MaterialApp.router(
  title: AppStrings.appName,
  ...
```

No `builder` clamping `MediaQuery.textScaler`.

## The fix

Per article:

```dart
MaterialApp.router(
  builder: (context, child) {
    final scaler = MediaQuery.textScalerOf(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: scaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.2),
      ),
      child: child!,
    );
  },
  ...
);
```

Tune max per article/product (1.1–1.3).

## Steps

1. Add `builder` to `MaterialApp.router` in `main.dart`.
2. Test iOS Settings → Larger Text → maximum; spot-check dashboard.

## Check it

`grep "clamp" lib/main.dart` → textScaler clamp present.

## Don't touch

- Individual `Text` `textScaleFactor` overrides.

## STOP if

- `material_ui` `MaterialApp` API differs — use package's builder slot.

## When you're done

Extreme system font sizes no longer break dashboard header.