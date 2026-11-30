import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/storage/secure_storage_service.dart';
import 'package:medarkan/features/auth/data/datasources/otp_request_limiter.dart';
import 'package:mocktail/mocktail.dart';

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockSecureStorageService storage;
  late Map<String, String> values;
  late DateTime now;
  late OtpRequestLimiter limiter;

  setUp(() {
    storage = MockSecureStorageService();
    values = <String, String>{};
    now = DateTime.utc(2026, 11, 17, 10);
    limiter = OtpRequestLimiter(storage: storage, now: () => now);

    when(() => storage.read(any())).thenAnswer(
      (invocation) async => values[invocation.positionalArguments[0] as String],
    );
    when(() => storage.write(any(), any())).thenAnswer((invocation) async {
      values[invocation.positionalArguments[0] as String] =
          invocation.positionalArguments[1] as String;
    });
    when(() => storage.delete(any())).thenAnswer((invocation) async {
      values.remove(invocation.positionalArguments[0] as String);
    });
  });

  test('blocks the fourth successful OTP inside the rolling hour', () async {
    const phone = '+201012345678';

    await limiter.recordSuccess(identifier: phone, channel: 'phone');
    now = now.add(const Duration(minutes: 10));
    await limiter.recordSuccess(identifier: phone, channel: 'phone');
    now = now.add(const Duration(minutes: 10));
    await limiter.recordSuccess(identifier: phone, channel: 'phone');

    expect(
      await limiter.retryAfterSeconds(identifier: phone, channel: 'phone'),
      40 * 60,
    );
  });

  test('allows another OTP when the oldest success leaves the hour', () async {
    const email = 'user@example.com';

    await limiter.recordSuccess(identifier: email, channel: 'email');
    now = now.add(const Duration(minutes: 10));
    await limiter.recordSuccess(identifier: email, channel: 'email');
    now = now.add(const Duration(minutes: 10));
    await limiter.recordSuccess(identifier: email, channel: 'email');
    now = DateTime.utc(2026, 11, 17, 11, 0, 1);

    expect(
      await limiter.retryAfterSeconds(identifier: email, channel: 'email'),
      isNull,
    );
  });

  test('keeps phone and email limits independent', () async {
    for (var i = 0; i < OtpRequestLimiter.maxRequests; i++) {
      await limiter.recordSuccess(
        identifier: '+201012345678',
        channel: 'phone',
      );
    }

    expect(
      await limiter.retryAfterSeconds(
        identifier: 'user@example.com',
        channel: 'email',
      ),
      isNull,
    );
  });
}
