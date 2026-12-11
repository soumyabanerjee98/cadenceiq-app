# Flutter UI essentials crosswalk (CadenceIQ)

Maps [flutter-ui-essentials](file:///Users/soumyabanerjee/.claude/skills/flutter-ui-essentials/SKILL.md) rules to this codebase. Catalog overlap points to a plan slug under `plans/`.

| Rule | Status | Notes / plan |
|------|--------|----------------|
| BottomPadding on vertical scrollables; no SafeArea wrapping scroll body | **Fail** | `SafePage` uses `SafeArea` on shell body (`lib/core/widgets/cadence_bottom_nav.dart:97-98`). Scrollables lack `viewPadding`/`BottomPadding`. → `safe-area-replacement.md` |
| Horizontal list page padding | **Fail** | Activity filter rows inside padded header (`lib/features/activities/activities_list_screen.dart:149-251`). → `horizontal-list-padding.md` |
| Scrollbar on vertical scrollables | **Fail** | No `Scrollbar` / no `scrollBehavior` override app-wide. → `scrollbars.md` |
| PrimaryScrollController with custom controller | **Fail** | `lib/features/activities/activities_list_screen.dart:25,64`; `lib/features/activities/sync_activities_list.dart:22`. → `statusbar-tap-scroll.md` |
| `orPlaceholder` / `isUsable` | **Fail** | No shared extension. Partial `??` in `lib/core/utils/formatters.dart`. → `never-show-null.md` |
| Locale date/time helpers | **Pass** | `Formatters` + `DateFormat` used widely (`lib/core/utils/formatters.dart`). |
| Locale number formatting | **Fail** | Raw `.toStringAsFixed` / interpolation in `Formatters` and UI. → `format-numbers-for-humans.md` |
| Tabular figures for metrics | **Fail** | `lib/core/widgets/metric_card.dart:60+`, activity/goal stat rows. → `tabular-figures.md` |
| BetterNetworkImage / fade + cache | **Fail** | `Image.network` in `profile_screen.dart:50`, `dashboard_screen.dart:180`, `update_profile_screen.dart:202`. → `smooth-image-loading.md` |
| Reserve image size | **Pass** | Avatar `width`/`height` set at all network avatar sites. |
| `keyboardType` + `autofillHints` | **Fail** | `CustomTextFormField` has optional `keyboardType` only; no autofill (`lib/core/widgets/text_form_field.dart`). Auth screens omit hints. |
| `textInputAction` + form flow | **Fail** | No `textInputAction` anywhere. → `text-input-action.md` |
| `AutofillGroup` on login/signup | **Fail** | `login_screen.dart`, `signup_screen.dart`. |
| `keyboardDismissBehavior: onDrag` | **Fail** | e.g. `login_screen.dart:74` `SingleChildScrollView` + fields. → `dismiss-keyboard-on-scroll.md` |
| Unfocus before modal (`FocusManager`) | **Fail** | `create_goal_screen.dart:89,115` `showDatePicker`; bottom sheets in `settings_screen.dart`. → `unfocus-before-modal.md` |
| `autocorrect: false` on email/name | **Fail** | `CustomTextFormField` / auth fields. |
| Name field formatters | **N/A** | No dedicated name-only field beyond profile text fields. |
| `GestureDetector` `HitTestBehavior.opaque` | **Fail** | `dashboard_screen.dart:171`, `warning_card.dart:65`, `app_animations.dart:65`, `main.dart:38` (tap to unfocus — use opaque if kept). → `gesture-detector-hit-area.md` |

## Vertical scrollables (Scrollbar + bottom inset audit)

Files containing vertical scrollables (each needs Scrollbar + dynamic bottom padding unless exempt):

- `lib/features/activities/activities_list_screen.dart` — CustomScrollView
- `lib/features/activities/sync_activities_list.dart` — ListView
- `lib/features/activities/activity_detail_screen.dart`
- `lib/features/profile/profile_screen.dart`
- `lib/features/summaries/summary_detail_screen.dart`
- `lib/features/goals/create_goal_screen.dart`
- `lib/features/settings/settings_screen.dart` — ListView fixed bottom 32 only
- `lib/features/dashboard/dashboard_screen.dart`
- `lib/features/credits/credits_screen.dart`
- `lib/features/goals/goal_detail_screen.dart`
- `lib/features/goals/goals_screen.dart`
- `lib/features/profile/update_profile_screen.dart`
- Auth: `login_screen.dart`, `signup_screen.dart`, `forgot_password_screen.dart`, `reset_password_screen.dart`, `otp_screen.dart`
- `lib/features/settings/strava_connect.dart`

## Text fields inventory

| File | Fields | Essentials gaps |
|------|--------|-----------------|
| `lib/core/widgets/text_form_field.dart` | Shared wrapper | autofill, textInputAction, autocorrect, focus chain |
| `lib/features/auth/login_screen.dart` | 2 | scroll dismiss, autofill group |
| `lib/features/auth/signup_screen.dart` | 4+ | same |
| `lib/features/goals/create_goal_screen.dart` | 4+ | unfocus before date picker |
| `lib/features/activities/activities_list_screen.dart` | search | n/a single field |
| `lib/features/profile/update_profile_screen.dart` | profile | name/email types |
| `lib/core/widgets/delete_account.dart` | 1 | password autofill |