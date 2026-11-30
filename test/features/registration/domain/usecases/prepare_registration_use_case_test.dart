import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:medarkan/features/registration/domain/usecases/prepare_registration_use_case.dart';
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
  late PrepareRegistrationUseCase useCase;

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
    useCase = PrepareRegistrationUseCase(
      authRepository: authRepository,
      registrationRepository: registrationRepository,
      draftStore: draftStore,
    );
  });

  test('rejects a registered phone before sending an OTP', () async {
    when(
      () => registrationRepository.isPhoneRegistered(draft.phone),
    ).thenAnswer((_) async => const ApiResult.success(true));

    final result = await useCase(draft);

    expect(result.isFailure, isTrue);
    expect(result.failureOrNull?.code, 'already_registered');
    verifyNever(
      () => authRepository.sendPhoneOtp(
        phone: draft.phone,
        shouldCreateUser: true,
      ),
    );
    verifyNever(() => draftStore.save(draft));
  });

  test('sends an OTP and saves the draft for an unregistered phone', () async {
    when(
      () => registrationRepository.isPhoneRegistered(draft.phone),
    ).thenAnswer((_) async => const ApiResult.success(false));
    when(
      () => authRepository.sendPhoneOtp(
        phone: draft.phone,
        shouldCreateUser: true,
      ),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(() => draftStore.save(draft)).thenReturn(null);

    final result = await useCase(draft);

    expect(result.isSuccess, isTrue);
    verify(
      () => authRepository.sendPhoneOtp(
        phone: draft.phone,
        shouldCreateUser: true,
      ),
    ).called(1);
    verify(() => draftStore.save(draft)).called(1);
  });

  test('does not send an OTP when the registration check fails', () async {
    const failure = NetworkFailure();
    when(
      () => registrationRepository.isPhoneRegistered(draft.phone),
    ).thenAnswer((_) async => const ApiResult.failure(failure));

    final result = await useCase(draft);

    expect(result.failureOrNull, failure);
    verifyNever(
      () => authRepository.sendPhoneOtp(
        phone: draft.phone,
        shouldCreateUser: true,
      ),
    );
    verifyNever(() => draftStore.save(draft));
  });
}
