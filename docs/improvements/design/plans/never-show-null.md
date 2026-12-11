# Fix: Users can see "null" or blank labels

- **Link**: https://flutterpro.design/details/md/never-show-null
- **Needs new dependency**: none

## Why

API fields that are null, empty, or the literal string `"null"` must never appear in the UI. A single shared guard keeps every screen consistent.

## Where

No `orPlaceholder` today (`grep` empty). Examples to migrate after adding the extension:

- `lib/features/profile/profile_screen.dart` — user name, bio, string fields on `_InfoRow`
- `lib/features/dashboard/dashboard_screen.dart` — `user` display strings
- `lib/core/widgets/activity_card.dart` — activity title if nullable
- Error messages already use `??` in places; that does not cover `"null"` or empty strings.

## The fix

Add `lib/core/utils/string_x.dart`:

```dart
extension StringX on String? {
  bool get isUsable =>
      this != null && this!.isNotEmpty && this != 'null';

  String orPlaceholder([String placeholder = '-']) {
    if (!isUsable) return placeholder;
    return this!;
  }
}
```

Use `(expr?.toString()).orPlaceholder()` for non-String chains.

## Steps

1. Add `string_x.dart` with the article extension.
2. Export or import it from screens showing API-backed `Text`.
3. Replace direct `Text(user?.field)` / `?? '-'` on display strings with `.orPlaceholder()` or `if (field.isUsable)`.
4. Update `Formatters.watts` / similar that use `?? "-"` to call `.orPlaceholder()` on string sources where applicable.

## Check it

`dart analyze` clean.

`grep -r "orPlaceholder" lib --include="*.dart" | wc -l` ≥ 5.

## Don't touch

- JSON parsing in `lib/models/` (storage layer, not display).

## STOP if

- A field intentionally shows empty space — use `isUsable` to hide instead of placeholder.

## When you're done

Profile, dashboard, and cards show "-" (or "N/A") instead of null-ish values.