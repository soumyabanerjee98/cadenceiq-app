# Fix: OTP screen requires an extra tap

- **Link**: https://flutterpro.design/details/md/autofocus-single-field
- **Needs new dependency**: none

## Why

OTP entry is the main purpose of the screen; keyboard should open immediately.

## Where

```dart
// lib/core/widgets/otp_pin.dart:29-35
return Pinput(
  defaultPinTheme: defaultPinTheme,
  ...
  onCompleted: onComplete,
);
```

No `autofocus: true`.

## The fix

```dart
return Pinput(
  autofocus: true,
  ...
);
```

Check `pinput` docs if property name is `autofocus` on `Pinput` (supported).

## Steps

1. Add `autofocus: true` to `OTPField` `Pinput`.
2. Open OTP route on device — keyboard visible without tap.

## Check it

`grep "autofocus" lib/core/widgets/otp_pin.dart` → 1.

## Don't touch

- Login (multiple actions + fields — article exempts).

## STOP if

- OTP embedded in multi-field page — do not autofocus there.

## When you're done

Verification code screen opens with keyboard ready.