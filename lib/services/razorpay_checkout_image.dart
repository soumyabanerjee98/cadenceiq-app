import 'dart:convert';

import 'package:cadenceiq/core/assets/assets.dart';
import 'package:flutter/services.dart';

abstract final class RazorpayCheckoutImage {
  static String? _cachedBase64;

  /// Base64-encoded PNG for Razorpay `image` checkout option.
  static Future<String?> checkoutLogoBase64() async {
    final cached = _cachedBase64;
    if (cached != null) return cached;
    try {
      final data = await rootBundle.load(AppImages.checkoutLogoPng);
      final encoded = base64Encode(data.buffer.asUint8List());
      _cachedBase64 = encoded;
      return encoded;
    } on Object {
      return null;
    }
  }
}