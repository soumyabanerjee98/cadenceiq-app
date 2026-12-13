import 'dart:async';

import 'package:cadenceiq/core/constants/app_identity.dart';
import 'package:cadenceiq/models/credits.dart';
import 'package:cadenceiq/services/razorpay_checkout_app_info.dart';
import 'package:cadenceiq/services/razorpay_checkout_image.dart';
import 'package:cadenceiq/services/razorpay_checkout_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayCheckoutCancelled implements Exception {
  const RazorpayCheckoutCancelled();
}

class RazorpayCheckoutException implements Exception {
  RazorpayCheckoutException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RazorpayCheckoutService {
  Razorpay? _razorpay;
  Completer<PaymentSuccessResponse>? _completer;

  Future<PaymentSuccessResponse> openCheckout({
    required CreditCheckoutResult checkout,
    required String prefillEmail,
    required Brightness brightness,
  }) async {
    _dispose();
    _razorpay = Razorpay();
    _completer = Completer<PaymentSuccessResponse>();

    void onSuccess(PaymentSuccessResponse response) {
      if (_completer != null && !_completer!.isCompleted) {
        _completer!.complete(response);
      }
      _dispose();
    }

    void onError(PaymentFailureResponse response) {
      if (_completer == null || _completer!.isCompleted) return;
      if (response.code == Razorpay.PAYMENT_CANCELLED) {
        _completer!.completeError(const RazorpayCheckoutCancelled());
      } else {
        _completer!.completeError(
          RazorpayCheckoutException(response.message ?? 'Payment failed'),
        );
      }
      _dispose();
    }

    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, onError);

    final logoBase64 = await RazorpayCheckoutImage.checkoutLogoBase64();
    final notes = await RazorpayCheckoutAppInfo.checkoutNotes();
    final options = <String, dynamic>{
      'key': checkout.keyId,
      'amount': checkout.amount,
      'currency': checkout.currency,
      'order_id': checkout.razorpayOrderId,
      'name': AppIdentity.displayName,
      'notes': notes,
      if (prefillEmail.isNotEmpty)
        'prefill': <String, dynamic>{'email': prefillEmail},
      if (logoBase64 != null) 'image': logoBase64,
      'theme': RazorpayCheckoutTheme.themeOptionsFor(brightness),
    };

    _razorpay!.open(options);
    return _completer!.future;
  }

  void _dispose() {
    _razorpay?.clear();
    _razorpay = null;
    _completer = null;
  }
}
