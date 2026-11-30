import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/config/screen_security_config.dart';

void main() {
  test('screen security is enabled by default', () {
    expect(ScreenSecurityConfig.enabled, isTrue);
  });
}
