import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/usecases/send_email_otp_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_state.dart';
import 'package:mocktail/mocktail.dart';

class MockSendEmailOtpUseCase extends Mock implements SendEmailOtpUseCase {}

void main() {
  late MockSendEmailOtpUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockSendEmailOtpUseCase();
  });

  group('EmailLoginCubit', () {
    blocTest<EmailLoginCubit, EmailLoginState>(
      'emits [EmailLoginFailure] when email format is invalid',
      build: () => EmailLoginCubit(sendEmailOtpUseCase: mockUseCase),
      act: (cubit) => cubit.submitEmail('invalid-email'),
      expect: () => [const EmailLoginFailure(InvalidEmailFailure())],
      verify: (_) {
        verifyNever(() => mockUseCase(email: any(named: 'email')));
      },
    );

    blocTest<EmailLoginCubit, EmailLoginState>(
      'emits [EmailLoginLoading, EmailLoginSuccess] on valid email and usecase success',
      setUp: () {
        when(
          () => mockUseCase(email: any(named: 'email')),
        ).thenAnswer((_) async => const ApiResult.success(null));
      },
      build: () => EmailLoginCubit(sendEmailOtpUseCase: mockUseCase),
      act: (cubit) => cubit.submitEmail('user@example.com'),
      expect: () => [
        const EmailLoginLoading(),
        const EmailLoginSuccess('user@example.com'),
      ],
    );

    blocTest<EmailLoginCubit, EmailLoginState>(
      'emits [EmailLoginLoading, EmailLoginFailure] when usecase returns failure',
      setUp: () {
        when(
          () => mockUseCase(email: any(named: 'email')),
        ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      },
      build: () => EmailLoginCubit(sendEmailOtpUseCase: mockUseCase),
      act: (cubit) => cubit.submitEmail('user@example.com'),
      expect: () => [
        const EmailLoginLoading(),
        const EmailLoginFailure(NetworkFailure()),
      ],
    );
  });
}
