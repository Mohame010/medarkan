import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';

class PrepareRegistrationUseCase {
  const PrepareRegistrationUseCase({
    required AuthRepository authRepository,
    required RegistrationRepository registrationRepository,
    required RegistrationDraftStore draftStore,
  }) : _authRepository = authRepository,
       _registrationRepository = registrationRepository,
       _draftStore = draftStore;

  final AuthRepository _authRepository;
  final RegistrationRepository _registrationRepository;
  final RegistrationDraftStore _draftStore;

  Future<ApiResult<void>> call(RegistrationDraft draft) async {
    final registrationCheck = await _registrationRepository.isPhoneRegistered(
      draft.phone,
    );
    if (registrationCheck.isFailure) {
      return ApiResult.failure(registrationCheck.failureOrNull!);
    }
    if (registrationCheck.dataOrNull ?? false) {
      return const ApiResult.failure(
        RegistrationFailure(
          message: 'already_registered',
          code: 'already_registered',
        ),
      );
    }

    final otpResult = draft.otpMethod == RegistrationOtpMethod.phone
        ? await _authRepository.sendPhoneOtp(
            phone: draft.phone,
            shouldCreateUser: true,
          )
        : await _authRepository.sendRegistrationEmailOtp(
            email: draft.email!,
          );
    if (otpResult.isSuccess) {
      _draftStore.save(draft);
      return const ApiResult.success(null);
    }
    return otpResult;
  }
}
