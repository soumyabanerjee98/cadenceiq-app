import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class RazorpayCheckoutTheme {
  static String colorToRazorpayHex(Color color) {
    final value = color.toARGB32() & 0xFFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static Map<String, String> themeOptionsFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return {
      'color': colorToRazorpayHex(AppColors.primary),
      'backdrop_color': colorToRazorpayHex(
        isDark ? AppColors.darkBackground : AppColors.textPrimary,
      ),
    };
  }
}