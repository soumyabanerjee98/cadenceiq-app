# Fix: Metric values jitter in cards

- **Link**: https://flutterpro.design/details/md/tabular-figures
- **Needs new dependency**: none

## Why

Stacked load/TSS/duration values should align and not shift width when digits change.

## Where

- `lib/core/widgets/metric_card.dart` — value `Text`
- `lib/features/activities/activity_detail_screen.dart` — metric grid
- `lib/features/dashboard/dashboard_screen.dart` — load metrics row

## The fix

```dart
Text(
  value,
  style: Theme.of(context).textTheme.titleLarge?.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
)
```

Apply to numeric value texts in columns/grids, not prose sentences.

## Steps

1. Add `fontFeatures` to `MetricCard` value style.
2. Apply to activity detail stat values and dashboard load trio.
3. Import `dart:ui` for `FontFeature`.

## Check it

`grep "tabularFigures" lib/core/widgets/metric_card.dart` → 1.

## Don't touch

- Body copy sentences with numbers inline.

## STOP if

- Theme already sets tabular on `titleLarge` globally — verify contrast in dark mode.

## When you're done

Dashboard load numbers line up in a column without horizontal jitter.