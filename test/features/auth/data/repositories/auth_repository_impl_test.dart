import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:medarkan/features/auth/data/datasources/otp_request_limiter.dart';
import 'package:medarkan/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockAuthRemoteDataSource mockDataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remoteDataSource: mockDataSource);
  });

  group('AuthRepositoryImpl error mapping', () {
    test('maps the app hourly OTP limit and preserves retry time', () async {
      when(
        () => mockDataSource.sendPhoneOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const OtpRateLimitException(1800));

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(
        result.failureOrNull,
        const RateLimitFailure(retryAfterSeconds: 1800),
      );
    });

    test('maps otp_expired to InvalidOrExpiredOtpFailure', () async {
      when(
        () => mockDataSource.verifyPhoneOtp(
          phone: any(named: 'phone'),
          token: any(named: 'token'),
        ),
      ).thenThrow(const AuthException('Token expired', code: 'otp_expired'));

      final result = await repository.verifyPhoneOtp(
        phone: '+201012345678',
        token: '123456',
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<InvalidOrExpiredOtpFailure>());
    });

    test('maps over_sms_send_rate_limit to RateLimitFailure', () async {
      when(
        () => mockDataSource.sendPhoneOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(
        const AuthException('Rate limited', code: 'over_sms_send_rate_limit'),
      );

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<RateLimitFailure>());
    });

    test('maps sms_send_failed to SmsSendFailure', () async {
      when(
        () => mockDataSource.sendPhoneOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(
        const AuthException('SMS send failed', code: 'sms_send_failed'),
      );

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<SmsSendFailure>());
    });

    test('maps an SMS provider HTTP 500 to SmsSendFailure', () async {
      when(
        () => mockDataSource.sendPhoneOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const AuthException('Provider failed', statusCode: '500'));

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(result.failureOrNull, isA<SmsSendFailure>());
    });

    test('maps an unavailable email provider to EmailSendFailure', () async {
      when(
        () => mockDataSource.sendEmailOtp(any()),
      ).thenThrow(const OtpDeliveryUnavailableException('email'));

      final result = await repository.sendEmailOtp(email: 'test@example.com');

      expect(result.failureOrNull, isA<EmailSendFailure>());
    });

    test('maps otp_disabled to AccountNotFoundFailure for login', () async {
      when(
        () => mockDataSource.sendPhoneOtp(any(), shouldCreateUser: false),
      ).thenThrow(
        const AuthException(
          'Signups not allowed for otp',
          code: 'otp_disabled',
        ),
      );

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(result.failureOrNull, isA<AccountNotFoundFailure>());
    });

    test('maps the phone OTP function user_not_found response', () async {
      when(
        () => mockDataSource.sendPhoneOtp(any(), shouldCreateUser: false),
      ).thenThrow(
        const AuthException(
          'Phone is not registered',
          statusCode: '404',
          code: 'user_not_found',
        ),
      );

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(result.failureOrNull, isA<AccountNotFoundFailure>());
    });

    test('maps SocketException to NetworkFailure', () async {
      when(
        () => mockDataSource.sendEmailOtp(any()),
      ).thenThrow(const SocketException('Failed host lookup'));

      final result = await repository.sendEmailOtp(email: 'test@example.com');

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('maps AuthRetryableFetchException to NetworkFailure', () async {
      when(
        () => mockDataSource.sendPhoneOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(
        AuthRetryableFetchException(
          message: 'ClientException with SocketException',
        ),
      );

      final result = await repository.sendPhoneOtp(
        phone: '+201012345678',
        shouldCreateUser: false,
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('maps unknown code to UnknownFailure', () async {
      when(() => mockDataSource.sendEmailOtp(any())).thenThrow(
        const AuthException('Strange issue', code: 'unexpected_code'),
      );

      final result = await repository.sendEmailOtp(email: 'test@example.com');

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<UnknownFailure>());
    });
  });
}
