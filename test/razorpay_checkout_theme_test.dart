import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/services/razorpay_checkout_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('colorToRazorpayHex', () {
    test('formats primary as uppercase 6-digit hex', () {
      expect(
        RazorpayCheckoutTheme.colorToRazorpayHex(AppColors.primary),
        '#FC4C02',
      );
    });
  });

  group('themeOptionsFor', () {
    test('light mode uses primary and textPrimary backdrop', () {
      final theme = RazorpayCheckoutTheme.themeOptionsFor(Brightness.light);
      expect(theme['color'], '#FC4C02');
      expect(theme['backdrop_color'], '#1A1A1A');
    });

    test('dark mode uses primary and darkBackground backdrop', () {
      final theme = RazorpayCheckoutTheme.themeOptionsFor(Brightness.dark);
      expect(theme['color'], '#FC4C02');
      expect(theme['backdrop_color'], '#121212');
    });
  });
}