import 'package:flutter/foundation.dart';

abstract final class ScreenSecurityConfig {
  static const bool _allowScreenshots = bool.fromEnvironment(
    'ALLOW_SCREENSHOTS',
    defaultValue: false,
  );

  static bool get enabled => !(kDebugMode && _allowScreenshots);
}
