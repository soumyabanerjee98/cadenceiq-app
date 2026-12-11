# UI/UX audit summary — CadenceIQ (2025-12-11)

## Scope

- **Platform:** iOS + Android (10 web-only catalog rules skipped).
- **Source:** 42-rule `DETAILS.md` catalog + flutter-ui-essentials crosswalk.
- **Code changes in audit session:** starter implementation landed for several plans (see below). Remaining plans: execute per `plans/*.md` in fresh sessions.

### Starter implementation (this session)

Partially implemented: `friendly-error-view`, `text-scale-factor`, `selection-color`, `gesture-detector-hit-area`, `haptic-feedback` (nav only), `autofocus-single-field`, `show-app-version`, `dismiss-keyboard-on-scroll` (login), `statusbar-tap-scroll` + `scrollbars` + `safe-area-replacement` (activities + shell/settings scaffolding via `BottomPadding`). Added `bottom_padding.dart`, `string_x.dart` (extension ready; migrate call sites per `never-show-null.md`).

## Catalog results

| Result | Count |
|--------|------:|
| Findings (documented) | 26 |
| N/A (no feature / already handled) | 10 |
| Skipped (web-only) | 6 |

**N/A examples:** Slidable teach, timezone notifications, phone format/dial-code, analytics screen names, strip Material ripples (`NoSplash` already), reserve image space (explicit avatar sizes), format dates (`Formatters` + `DateFormat`).

## Deliverables

| File | Purpose |
|------|---------|
| [findings.md](findings.md) | User-facing finding copy + links |
| [essentials-checklist.md](essentials-checklist.md) | Essentials pass with file references |
| [plans/*.md](plans/) | 26 self-contained implementation plans |
| [articles/*.md](articles/) | Downloaded article source (reference for executors) |

## Suggested execution order

1. **Foundation:** `never-show-null`, `safe-area-replacement`, `friendly-error-view`, `selection-color`, `text-scale-factor`
2. **Forms:** `text-input-action`, `dismiss-keyboard-on-scroll`, `unfocus-before-modal`, `autofocus-single-field`
3. **Lists / chrome:** `scrollbars`, `statusbar-tap-scroll`, `bottom-nav-reselect`, `horizontal-list-padding`, `shader-mask`, `tab-visibility`, `progressive-fade`
4. **Polish:** `smooth-image-loading`, `google-fonts-glitch`, `precache-icons`, `format-numbers-for-humans`, `tabular-figures`, `haptic-feedback`, `gesture-detector-hit-area`, `show-app-version`
5. **Sheets / release:** `smooth-draggable-bottom-sheets`, `adaptive-sheet-route`, `in-app-changelog`

Run **one plan per Agent session**; attach **flutter-ui-essentials** when editing `lib/`.

## Next step

Open any file in `plans/` and prompt: *Execute this plan only; apply flutter-ui-essentials on touched code; run dart analyze.*