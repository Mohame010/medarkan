import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/usecases/send_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_state.dart';
import 'package:mocktail/mocktail.dart';

class MockSendPhoneOtpUseCase extends Mock implements SendPhoneOtpUseCase {}

void main() {
  late MockSendPhoneOtpUseCase mockUseCase;

  setUp(() {
    mockUseCase = MockSendPhoneOtpUseCase();
  });

  group('PhoneLoginCubit', () {
    blocTest<PhoneLoginCubit, PhoneLoginState>(
      'emits [PhoneLoginFailure] when phone format is invalid',
      build: () => PhoneLoginCubit(sendPhoneOtpUseCase: mockUseCase),
      act: (cubit) => cubit.submitPhone('123'),
      expect: () => [const PhoneLoginFailure(InvalidPhoneFailure())],
      verify: (_) {
        verifyNever(
          () => mockUseCase(
            phone: any(named: 'phone'),
            shouldCreateUser: any(named: 'shouldCreateUser'),
          ),
        );
      },
    );

    blocTest<PhoneLoginCubit, PhoneLoginState>(
      'emits [PhoneLoginLoading, PhoneLoginSuccess] on valid phone and usecase success',
      setUp: () {
        when(
          () =>
              mockUseCase(phone: any(named: 'phone'), shouldCreateUser: false),
        ).thenAnswer((_) async => const ApiResult.success(null));
      },
      build: () => PhoneLoginCubit(sendPhoneOtpUseCase: mockUseCase),
      act: (cubit) => cubit.submitPhone('01012345678'),
      expect: () => [
        const PhoneLoginLoading(),
        const PhoneLoginSuccess('+201012345678'),
      ],
      verify: (_) {
        verify(
          () => mockUseCase(phone: '+201012345678', shouldCreateUser: false),
        ).called(1);
      },
    );

    blocTest<PhoneLoginCubit, PhoneLoginState>(
      'emits [PhoneLoginLoading, PhoneLoginFailure] when usecase returns failure',
      setUp: () {
        when(
          () =>
              mockUseCase(phone: any(named: 'phone'), shouldCreateUser: false),
        ).thenAnswer((_) async => const ApiResult.failure(RateLimitFailure()));
      },
      build: () => PhoneLoginCubit(sendPhoneOtpUseCase: mockUseCase),
      act: (cubit) => cubit.submitPhone('01012345678'),
      expect: () => [
        const PhoneLoginLoading(),
        const PhoneLoginFailure(RateLimitFailure()),
      ],
    );
  });
}
