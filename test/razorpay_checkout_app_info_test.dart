import 'package:cadenceiq/core/constants/app_identity.dart';
import 'package:cadenceiq/services/razorpay_checkout_app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notesForApplicationId includes app name and id', () {
    const testId = 'com.cadenceiq.cadenceiq';
    final notes = RazorpayCheckoutAppInfo.notesForApplicationId(testId);
    expect(notes['app_name'], AppIdentity.displayName);
    expect(notes['app_id'], testId);
  });
}