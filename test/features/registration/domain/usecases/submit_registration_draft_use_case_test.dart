import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:medarkan/features/registration/domain/usecases/submit_registration_draft_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockRegistrationRepository extends Mock
    implements RegistrationRepository {}

class MockRegistrationDraftStore extends Mock
    implements RegistrationDraftStore {}

void main() {
  late MockAuthRepository authRepository;
  late MockRegistrationRepository registrationRepository;
  late MockRegistrationDraftStore draftStore;
  late SubmitRegistrationDraftUseCase useCase;

  const draft = PractitionerDraft(
    phone: '+201012345678',
    role: UserRole.pharmacist,
    fullName: 'Ahmed Mohamed Ali',
    governorateId: 1,
    universityId: 1,
    graduationYear: 2020,
  );

  setUp(() {
    authRepository = MockAuthRepository();
    registrationRepository = MockRegistrationRepository();
    draftStore = MockRegistrationDraftStore();
    useCase = SubmitRegistrationDraftUseCase(
      draftStore: draftStore,
      registrationRepository: registrationRepository,
      authRepository: authRepository,
    );
  });

  test('keeps already_registered as a visible failure after OTP', () async {
    const failure = RegistrationFailure(
      message: 'already_registered',
      code: 'already_registered',
    );
    when(() => draftStore.draft).thenReturn(draft);
    when(
      () => authRepository.currentUser,
    ).thenReturn(const AuthUser(id: 'user-id', phone: '+201012345678'));
    when(
      () => registrationRepository.registerPractitioner(draft),
    ).thenAnswer((_) async => const ApiResult.failure(failure));
    when(() => draftStore.clear()).thenReturn(null);

    final result = await useCase();

    expect(result.failureOrNull, failure);
    verify(() => draftStore.clear()).called(1);
  });

  test('skips updatePassword when otpMethod is none', () async {
    const noOtpDraft = PractitionerDraft(
      phone: '+201012345678',
      role: UserRole.pharmacist,
      fullName: 'Ahmed Mohamed Ali',
      governorateId: 1,
      universityId: 1,
      graduationYear: 2020,
      otpMethod: RegistrationOtpMethod.none,
      password: 'Password123!',
    );
    when(() => draftStore.draft).thenReturn(noOtpDraft);
    when(
      () => authRepository.currentUser,
    ).thenReturn(const AuthUser(id: 'user-id', phone: '+201012345678'));
    when(
      () => registrationRepository.registerPractitioner(noOtpDraft),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(() => draftStore.clear()).thenReturn(null);

    final result = await useCase();

    expect(result.isSuccess, isTrue);
    verifyNever(() => authRepository.updatePassword(any()));
    verify(() => draftStore.clear()).called(1);
  });

  test('calls updatePassword when otpMethod is phone', () async {
    const phoneOtpDraft = PractitionerDraft(
      phone: '+201012345678',
      role: UserRole.pharmacist,
      fullName: 'Ahmed Mohamed Ali',
      governorateId: 1,
      universityId: 1,
      graduationYear: 2020,
      otpMethod: RegistrationOtpMethod.phone,
      password: 'Password123!',
    );
    when(() => draftStore.draft).thenReturn(phoneOtpDraft);
    when(
      () => authRepository.currentUser,
    ).thenReturn(const AuthUser(id: 'user-id', phone: '+201012345678'));
    when(
      () => registrationRepository.registerPractitioner(phoneOtpDraft),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(
      () => authRepository.updatePassword('Password123!'),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(() => draftStore.clear()).thenReturn(null);

    final result = await useCase();

    expect(result.isSuccess, isTrue);
    verify(() => authRepository.updatePassword('Password123!')).called(1);
    verify(() => draftStore.clear()).called(1);
  });
}
