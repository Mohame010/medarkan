import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:medarkan/features/registration/domain/usecases/submit_registration_draft_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements AuthRepository {}

class _Registration extends Mock implements RegistrationRepository {}

class _Store extends Mock implements RegistrationDraftStore {}

void main() {
  const draft = LegalConsultantDraft(
    phone: '+201012345678',
    fullName: 'Ahmed Mohamed Ali Hassan',
    governorateId: 1,
    barRegistrationNumber: '12345',
    barBranchId: 2,
    barGrade: 'appeal_courts',
    barFirstRegistrationYear: 2014,
    specialties: ['lease_property'],
    bio: 'Legal consultant for pharmacy businesses',
    hourlyRatePiasters: 250000,
    consent: true,
  );

  test(
    'phone-bound OTP completion submits the consultant draft once',
    () async {
      final auth = _Auth();
      final repository = _Registration();
      final store = _Store();
      when(() => store.draft).thenReturn(draft);
      when(
        () => auth.currentUser,
      ).thenReturn(const AuthUser(id: 'user-id', phone: '+201012345678'));
      when(
        () => repository.registerLegalConsultant(draft),
      ).thenAnswer((_) async => const ApiResult.success(null));
      when(store.clear).thenReturn(null);

      final result = await SubmitRegistrationDraftUseCase(
        draftStore: store,
        registrationRepository: repository,
        authRepository: auth,
      )();

      expect(result.isSuccess, isTrue);
      expect(draft.role, UserRole.legalConsultant);
      expect(draft.hourlyRatePiasters, 250000);
      verify(() => repository.registerLegalConsultant(draft)).called(1);
      verify(store.clear).called(1);
    },
  );
}
