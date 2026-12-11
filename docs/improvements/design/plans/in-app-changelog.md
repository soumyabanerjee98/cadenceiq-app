# Fix: No what's-new after app updates

- **Link**: https://flutterpro.design/details/md/in-app-changelog
- **Needs new dependency**: none (`package_info_plus`, `shared_preferences` already)

## Why

Users should see release notes automatically once per version after upgrading.

## Where

No `changelog|whats_new|last_seen_version` in `lib/`. `package_info_plus` used in settings only.

## The fix

Follow article: store `lastSeenVersion` in `SharedPreferences`; on app start (post-auth shell), if `packageInfo.version` differs, show modal/page with changelog entries keyed by version; then save version.

Maintain `lib/core/constants/release_notes.dart` map `version → List<String> bullets`.

## Steps

1. Add release notes map for `1.1.0` and forward.
2. Add `WhatsNewController` checking version in `MainShell` or dashboard init.
3. Present full-screen dialog or bottom sheet listing notes; dismiss saves prefs.
4. Do not bury-only in settings.

## Check it

`grep "lastSeenVersion\|whats_new" lib` → matches after implementation.

## Don't touch

- App Store release notes API (use bundled copy).

## STOP if

- Article requires assets not in repo — use simple `AlertDialog` first.

## When you're done

Bump version in pubspec, launch app — what's-new appears once.