# Fix: Avatars pop in without a calm load state

- **Link**: https://flutterpro.design/details/md/smooth-image-loading
- **Needs new dependency**: `image_fade` (article); optional `extended_image` if you adopt resize pattern from flutter-ui-essentials

## Why

Network avatars should show a light grey placeholder, fade in, and fail with a subtle icon—not initials swapping abruptly (current `loadingBuilder` on `Image.network`).

## Where

- `lib/features/profile/profile_screen.dart:50-78` — `Image.network` with initials placeholder
- `lib/features/dashboard/dashboard_screen.dart:180-205`
- `lib/features/profile/update_profile_screen.dart:202-229`

## The fix

Per article, add `BetterNetworkImage` (or inline `ImageFade`) in `lib/core/widgets/better_network_image.dart` using `ImageFade` + grey placeholder + `Icons.broken_image_outlined` error.

Replace the three `Image.network` avatar branches with `BetterNetworkImage(url, width: …, height: …, fit: BoxFit.cover)`. Keep initials as **error** fallback only if product requires—or use broken icon per article.

## Steps

1. `flutter pub add image_fade` (and `extended_image` if using resize helper from essentials).
2. Add widget per article/essentials skill sample.
3. Replace avatar `Image.network` in the three files.
4. Run app: profile and dashboard avatars fade in.

## Check it

`dart analyze` clean.

`grep "Image.network" lib/features/profile lib/features/dashboard` → 0 matches for avatars.

## Don't touch

- `Image.file` on update profile (local file).

## STOP if

- Pub add blocked — stop and report.

## When you're done

Avatars load with grey box + fade; failures show subtle broken-image icon.