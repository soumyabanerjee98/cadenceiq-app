import 'package:cadenceiq/core/constants/app_strings.dart';

abstract final class AppIdentity {
  static const String displayName = AppStrings.appName;

  /// Android [applicationId] / iOS bundle identifier.
  static const String applicationId = 'com.cadenceiq.cadenceiq';
}