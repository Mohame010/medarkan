import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/domain/usecases/send_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/send_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/verify_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/verify_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_state.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/submit_registration_draft_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockVerifyPhoneOtpUseCase extends Mock implements VerifyPhoneOtpUseCase {}

class MockVerifyEmailOtpUseCase extends Mock implements VerifyEmailOtpUseCase {}

class MockSendPhoneOtpUseCase extends Mock implements SendPhoneOtpUseCase {}

class MockSendEmailOtpUseCase extends Mock implements SendEmailOtpUseCase {}

class MockSubmitRegistrationDraftUseCase extends Mock
    implements SubmitRegistrationDraftUseCase {}

class MockClearRegistrationDraftUseCase extends Mock
    implements ClearRegistrationDraftUseCase {}

void main() {
  late MockVerifyPhoneOtpUseCase mockVerifyPhone;
  late MockVerifyEmailOtpUseCase mockVerifyEmail;
  late MockSendPhoneOtpUseCase mockSendPhone;
  late MockSendEmailOtpUseCase mockSendEmail;
  late MockSubmitRegistrationDraftUseCase mockSubmitDraft;
  late MockClearRegistrationDraftUseCase mockClearDraft;

  setUp(() {
    mockVerifyPhone = MockVerifyPhoneOtpUseCase();
    mockVerifyEmail = MockVerifyEmailOtpUseCase();
    mockSendPhone = MockSendPhoneOtpUseCase();
    mockSendEmail = MockSendEmailOtpUseCase();
    mockSubmitDraft = MockSubmitRegistrationDraftUseCase();
    mockClearDraft = MockClearRegistrationDraftUseCase();

    when(
      () => mockSubmitDraft(),
    ).thenAnswer((_) async => const ApiResult.success(null));
  });

  group('OtpVerificationCubit', () {
    const target = PhoneTarget('+201012345678');
    const testUser = AuthUser(id: 'u1', phone: '+201012345678');

    blocTest<OtpVerificationCubit, OtpVerificationState>(
      'emits failure when OTP length is not 6',
      build: () => OtpVerificationCubit(
        target: target,
        verifyPhoneOtpUseCase: mockVerifyPhone,
        verifyEmailOtpUseCase: mockVerifyEmail,
        sendPhoneOtpUseCase: mockSendPhone,
        sendEmailOtpUseCase: mockSendEmail,
        submitRegistrationDraftUseCase: mockSubmitDraft,
        clearRegistrationDraftUseCase: mockClearDraft,
      ),
      act: (cubit) => cubit.verifyOtp('123'),
      expect: () => [
        isA<OtpVerificationState>()
            .having((s) => s.status, 'status', OtpVerificationStatus.failure)
            .having(
              (s) => s.failure,
              'failure',
              isA<InvalidOrExpiredOtpFailure>(),
            ),
      ],
      verify: (_) {
        verifyNever(
          () => mockVerifyPhone(
            phone: any(named: 'phone'),
            token: any(named: 'token'),
          ),
        );
      },
    );

    blocTest<OtpVerificationCubit, OtpVerificationState>(
      'emits [verifying, success] on valid 6-digit OTP verification and successful draft submission',
      setUp: () {
        when(
          () => mockVerifyPhone(
            phone: any(named: 'phone'),
            token: any(named: 'token'),
          ),
        ).thenAnswer((_) async => const ApiResult.success(testUser));
      },
      build: () => OtpVerificationCubit(
        target: target,
        verifyPhoneOtpUseCase: mockVerifyPhone,
        verifyEmailOtpUseCase: mockVerifyEmail,
        sendPhoneOtpUseCase: mockSendPhone,
        sendEmailOtpUseCase: mockSendEmail,
        submitRegistrationDraftUseCase: mockSubmitDraft,
        clearRegistrationDraftUseCase: mockClearDraft,
      ),
      act: (cubit) => cubit.verifyOtp('123456'),
      expect: () => [
        isA<OtpVerificationState>().having(
          (s) => s.status,
          'status',
          OtpVerificationStatus.verifying,
        ),
        isA<OtpVerificationState>()
            .having((s) => s.status, 'status', OtpVerificationStatus.success)
            .having((s) => s.failure, 'failure', isNull),
      ],
      verify: (_) {
        verify(() => mockSubmitDraft()).called(1);
      },
    );

    blocTest<OtpVerificationCubit, OtpVerificationState>(
      'emits [verifying, failure] when verify phone OTP returns failure',
      setUp: () {
        when(
          () => mockVerifyPhone(
            phone: any(named: 'phone'),
            token: any(named: 'token'),
          ),
        ).thenAnswer(
          (_) async => const ApiResult.failure(InvalidOrExpiredOtpFailure()),
        );
      },
      build: () => OtpVerificationCubit(
        target: target,
        verifyPhoneOtpUseCase: mockVerifyPhone,
        verifyEmailOtpUseCase: mockVerifyEmail,
        sendPhoneOtpUseCase: mockSendPhone,
        sendEmailOtpUseCase: mockSendEmail,
        submitRegistrationDraftUseCase: mockSubmitDraft,
        clearRegistrationDraftUseCase: mockClearDraft,
      ),
      act: (cubit) => cubit.verifyOtp('123456'),
      expect: () => [
        isA<OtpVerificationState>().having(
          (s) => s.status,
          'status',
          OtpVerificationStatus.verifying,
        ),
        isA<OtpVerificationState>()
            .having((s) => s.status, 'status', OtpVerificationStatus.failure)
            .having(
              (s) => s.failure,
              'failure',
              isA<InvalidOrExpiredOtpFailure>(),
            ),
      ],
    );

    blocTest<OtpVerificationCubit, OtpVerificationState>(
      'ignores duplicate verification while a request is in progress',
      setUp: () {
        final result = Completer<ApiResult<AuthUser>>();
        when(
          () => mockVerifyPhone(
            phone: any(named: 'phone'),
            token: any(named: 'token'),
          ),
        ).thenAnswer((_) => result.future);

        when(
          () => mockVerifyPhone(phone: target.destination, token: '123456'),
        ).thenAnswer((_) {
          scheduleMicrotask(
            () => result.complete(
              const ApiResult.failure(InvalidOrExpiredOtpFailure()),
            ),
          );
          return result.future;
        });
      },
      build: () => OtpVerificationCubit(
        target: target,
        verifyPhoneOtpUseCase: mockVerifyPhone,
        verifyEmailOtpUseCase: mockVerifyEmail,
        sendPhoneOtpUseCase: mockSendPhone,
        sendEmailOtpUseCase: mockSendEmail,
        submitRegistrationDraftUseCase: mockSubmitDraft,
        clearRegistrationDraftUseCase: mockClearDraft,
      ),
      act: (cubit) async {
        final firstRequest = cubit.verifyOtp('123456');
        await cubit.verifyOtp('123456');
        await firstRequest;
      },
      expect: () => [
        isA<OtpVerificationState>().having(
          (s) => s.status,
          'status',
          OtpVerificationStatus.verifying,
        ),
        isA<OtpVerificationState>()
            .having((s) => s.status, 'status', OtpVerificationStatus.failure)
            .having(
              (s) => s.failure,
              'failure',
              isA<InvalidOrExpiredOtpFailure>(),
            ),
      ],
      verify: (_) {
        verify(
          () => mockVerifyPhone(phone: target.destination, token: '123456'),
        ).called(1);
      },
    );
  });
}
