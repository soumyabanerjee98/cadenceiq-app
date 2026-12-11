# Fix: Keyboard cannot move between form fields

- **Link**: https://flutterpro.design/details/md/text-input-action
- **Needs new dependency**: none

## Why

Multi-field auth and goal forms should use Next/Done on the keyboard to move focus and submit.

## Where

- `lib/core/widgets/text_form_field.dart` — no `textInputAction` / `onFieldSubmitted`
- `lib/features/auth/login_screen.dart` — 2 fields
- `lib/features/auth/signup_screen.dart` — multiple fields
- `lib/features/auth/reset_password_screen.dart`, `forgot_password_screen.dart`
- `lib/features/goals/create_goal_screen.dart`

## The fix

Extend `CustomTextFormField` with:

- `TextInputAction? textInputAction`
- `void Function(String)? onFieldSubmitted`
- `FocusNode? focusNode`

Pass through to inner `TextFormField`. Auth screens: chain `FocusNode`s — email `TextInputAction.next`, password `TextInputAction.done` + `onFieldSubmitted: (_) => _login()`.

## Steps

1. Add parameters to `CustomTextFormField` and wire to `TextFormField`.
2. Login: create `_emailFocus`, `_passwordFocus`; email next → password; password done → `_login()`.
3. Signup/reset: same pattern per field order.
4. Multiline fields in create goal: leave default (newline).

## Check it

`grep "textInputAction" lib/features/auth/login_screen.dart` → ≥ 2.

## Don't touch

- `activities_list_screen` search (single field).

## STOP if

- Form uses `onChanged` only without `FocusNode` — add nodes minimally.

## When you're done

Login: Next moves to password; Done submits without tapping Sign In.