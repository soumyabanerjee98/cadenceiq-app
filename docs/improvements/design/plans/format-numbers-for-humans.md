# Fix: Large counts and metrics lack locale grouping

- **Link**: https://flutterpro.design/details/md/format-numbers-for-humans
- **Needs new dependency**: none (`intl` present)

## Why

Credits balance, calories, and large loads should use locale-aware separators.

## Where

- `lib/core/utils/formatters.dart` — `load`, `calories`, `distanceKm` use raw formatting
- `lib/features/credits/credits_screen.dart:64` — `'${credits.balance}'`
- `lib/features/settings/settings_screen.dart:92` — credits subtitle

## The fix

Add to `formatters.dart` (or `num_x.dart` per essentials):

```dart
String humanizedCount({int? decimalDigits}) =>
  NumberFormat.decimalPatternDigits(decimalDigits: decimalDigits).format(this);
```

Use on counts/balances; keep IDs and years unformatted.

## Steps

1. Add `NumX` extension with `humanizedCount` / `humanizedCompact` per essentials.
2. Update `Formatters.calories`, credits UI, any `Text` showing large integers.
3. Do not format order-like IDs.

## Check it

`grep "NumberFormat" lib/core/utils/formatters.dart` → ≥ 1.

## Don't touch

- Percent strings already human (`Formatters.percent`).

## STOP if

- Imperial distance strings need one decimal — use pattern with `decimalDigits: 1`.

## When you're done

Credits balance shows grouped digits per device locale.