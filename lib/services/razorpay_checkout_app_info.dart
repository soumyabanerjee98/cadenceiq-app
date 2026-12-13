import 'package:cadenceiq/core/constants/app_identity.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract final class RazorpayCheckoutAppInfo {
  static Map<String, String>? _cachedNotes;

  static Map<String, String> notesForApplicationId(String applicationId) {
    return {
      'app_name': AppIdentity.displayName,
      'app_id': applicationId,
    };
  }

  /// Razorpay `notes` for attributing payments to this mobile app.
  static Future<Map<String, String>> checkoutNotes() async {
    final cached = _cachedNotes;
    if (cached != null) return cached;

    var applicationId = AppIdentity.applicationId;
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.packageName.isNotEmpty) {
        applicationId = info.packageName;
      }
    } on Object {
      // Fall back to [AppIdentity.applicationId].
    }

    _cachedNotes = notesForApplicationId(applicationId);
    return _cachedNotes!;
  }
}