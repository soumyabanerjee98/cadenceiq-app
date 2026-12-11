# Fix: Keyboard stays up when scrolling forms

- **Link**: https://flutterpro.design/details/md/dismiss-keyboard-on-scroll
- **Needs new dependency**: none

## Why

On login/signup/profile forms, scrolling should dismiss the keyboard.

## Where

```dart
// lib/features/auth/login_screen.dart:74
child: SingleChildScrollView(
  padding: EdgeInsets.all(padding),
```

Same pattern: `signup_screen.dart`, `forgot_password_screen.dart`, `reset_password_screen.dart`, `update_profile_screen.dart`, `create_goal_screen.dart` scroll parents with fields.

## The fix

```dart
SingleChildScrollView(
  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
  ...
)
```

For `ListView`/`CustomScrollView` wrapping fields, same property.

Do **not** add on chat-like screens (none in app).

## Steps

1. Add `keyboardDismissBehavior: onDrag` to each scrollable listed in Where.
2. Verify OTP screen unchanged if single-purpose.

## Check it

`grep "keyboardDismissBehavior" lib/features/auth/login_screen.dart` → 1.

## Don't touch

- Activities search header (optional; single field at top).

## STOP if

- Scrollable is inside `PageView` with disabled physics — apply on inner scroll only.

## When you're done

On Login, focus password, drag scroll — keyboard closes.