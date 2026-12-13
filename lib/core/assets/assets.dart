class AppImages {
  static const base = 'assets/images';

  static const logoIcon = '$base/cadenceiq-logo-icon.svg';
  /// PNG app icon for Razorpay checkout (`image` supports base64 or HTTPS).
  static const checkoutLogoPng = '$base/play_store_512.png';
  static const googleIcon = '$base/google-logo-icon.svg';
  static const facebookIcon = '$base/facebook-logo-icon.svg';
  static const appleIcon = '$base/apple-logo-icon.svg';
  static const appleIconDark = '$base/apple-logo-icon-dark.svg';
  static const stravaIcon = '$base/strava-icon.svg';
  static const stravaIconText = '$base/strava-ar21.svg';

  static const onboarding_1 = '$base/onboarding-1.jpg';
  static const onboarding_2 = '$base/onboarding-2.jpg';
  static const onboarding_3 = '$base/onboarding-3.jpg';
  static const onboarding_4 = '$base/onboarding-4.jpg';

  /// First-paint assets for splash warmup (logo, Strava, onboarding).
  static const criticalPrecachePaths = [
    logoIcon,
    stravaIcon,
    stravaIconText,
    onboarding_1,
    onboarding_2,
    onboarding_3,
    onboarding_4,
  ];
}

class AppLotties {
  static const base = 'assets/lotties';

  static const aiLoading = '$base/ai-loading.json';
}
