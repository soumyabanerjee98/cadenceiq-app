import 'package:cadenceiq/models/credits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseCreditBalance', () {
    test('reads creditBalance', () {
      expect(
        parseCreditBalance({'creditBalance': 40}),
        40,
      );
    });

    test('falls back to aiCreditBalance', () {
      expect(
        parseCreditBalance({'aiCreditBalance': 12}),
        12,
      );
    });

    test('prefers creditBalance when both present', () {
      expect(
        parseCreditBalance({
          'creditBalance': 50,
          'aiCreditBalance': 12,
        }),
        50,
      );
    });
  });

  group('CreditCheckoutResult', () {
    test('parses live checkout response', () {
      final checkout = CreditCheckoutResult.fromJson({
        'purchaseId': 'p1',
        'razorpayOrderId': 'order_1',
        'amount': 499,
        'currency': 'INR',
        'keyId': 'rzp_test',
        'credits': 100,
      });
      expect(checkout.purchaseId, 'p1');
      expect(checkout.razorpayOrderId, 'order_1');
      expect(checkout.devMode, false);
    });

    test('parses test mode checkout', () {
      final checkout = CreditCheckoutResult.fromJson({
        'purchaseId': 'p1',
        'amount': 499,
        'currency': 'INR',
        'keyId': '',
        'credits': 100,
        'devMode': true,
      });
      expect(checkout.devMode, true);
    });
  });
}