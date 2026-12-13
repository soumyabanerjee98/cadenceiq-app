import 'package:cadenceiq/services/razorpay_checkout_image.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('checkout logo asset loads as base64', () async {
    final encoded = await RazorpayCheckoutImage.checkoutLogoBase64();
    expect(encoded, isNotNull);
    expect(encoded!.length, greaterThan(100));
  });
}