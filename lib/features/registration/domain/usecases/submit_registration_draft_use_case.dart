import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';

class SubmitRegistrationDraftUseCase {
  const SubmitRegistrationDraftUseCase({
    required RegistrationDraftStore draftStore,
    required RegistrationRepository registrationRepository,
    required AuthRepository authRepository,
  }) : _draftStore = draftStore,
       _registrationRepository = registrationRepository,
       _authRepository = authRepository;

  final RegistrationDraftStore _draftStore;
  final RegistrationRepository _registrationRepository;
  final AuthRepository _authRepository;

  Future<ApiResult<void>> call() async {
    final draft = _draftStore.draft;
    if (draft == null) {
      return const ApiResult.success(null);
    }

    final currentUser = _authRepository.currentUser;
    if (currentUser == null) {
      return const ApiResult.failure(
        RegistrationFailure(
          message: 'No authenticated user found',
          code: 'unauthorized',
        ),
      );
    }

    final identityMatches = draft.otpMethod.name == 'email'
        ? currentUser.email?.trim().toLowerCase() == draft.email
        : PhoneNormalizer.normalize(currentUser.phone ?? '') ==
              PhoneNormalizer.normalize(draft.phone);
    if (!identityMatches) {
      _draftStore.clear();
      return const ApiResult.failure(
        RegistrationFailure(
          message: 'Verified phone does not match registration draft',
          code: 'phone_mismatch',
        ),
      );
    }

    if (draft.otpMethod.name == 'phone' && draft.email != null) {
      final emailResult = await _authRepository.updateCurrentUserEmail(
        email: draft.email!,
      );
      if (emailResult.isFailure) return emailResult;
    }

    final ApiResult<void> rpcResult = switch (draft) {
      PractitionerDraft() => await _registrationRepository.registerPractitioner(
        draft,
      ),
      PharmacyOwnerDraft() =>
        await _registrationRepository.registerPharmacyOwner(draft),
      LegalConsultantDraft() =>
        await _registrationRepository.registerLegalConsultant(draft),
    };

    if (rpcResult.isSuccess) {
      if (draft.password != null &&
          draft.otpMethod != RegistrationOtpMethod.none) {
        final passwordResult = await _authRepository.updatePassword(
          draft.password!,
        );
        if (passwordResult.isFailure) return passwordResult;
      }
      _draftStore.clear();
      return const ApiResult.success(null);
    }

    final failure = rpcResult.failureOrNull;
    if (failure is RegistrationFailure &&
        failure.code == 'already_registered') {
      // A race or stale client can still reach this point after the preflight
      // check. Clear the draft, but keep the failure visible to the user.
      _draftStore.clear();
    }

    return rpcResult;
  }
}
