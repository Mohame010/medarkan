import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/features/registration/domain/usecases/submit_registration_draft_use_case.dart';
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
    required SubmitRegistrationDraftUseCase submitDraft,
  }) : _authRepository = authRepository,
       _registrationRepository = registrationRepository,
       _draftStore = draftStore,
       _submitDraft = submitDraft;

  final AuthRepository _authRepository;
  final RegistrationRepository _registrationRepository;
  final RegistrationDraftStore _draftStore;
  final SubmitRegistrationDraftUseCase _submitDraft;

  Future<ApiResult<void>> call(RegistrationDraft draft) async {
    if (draft.password == null || !PasswordPolicy.isValid(draft.password!)) {
      return const ApiResult.failure(
        RegistrationFailure(
          message: 'Invalid password',
          code: 'invalid_password',
        ),
      );
    }
    final availability = await _authRepository.otpAvailability();
    if (availability.isFailure) {
      return ApiResult.failure(availability.failureOrNull!);
    }
    final otp = availability.dataOrNull!;
    if ((draft.otpMethod == RegistrationOtpMethod.phone && !otp.whatsApp) ||
        (draft.otpMethod == RegistrationOtpMethod.email && !otp.email) ||
        (draft.otpMethod == RegistrationOtpMethod.none &&
            (otp.whatsApp || otp.email))) {
      return const ApiResult.failure(RegistrationFailure(
        message: 'OTP method unavailable', code: 'otp_method_unavailable'));
    }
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

    if (draft.otpMethod == RegistrationOtpMethod.none) {
      _draftStore.save(draft);
      final created = await _authRepository.createWithoutOtp(
        phone: draft.phone,
        password: draft.password!,
        email: draft.email,
      );
      if (created.isFailure) {
        _draftStore.clear();
        return ApiResult.failure(created.failureOrNull!);
      }
      return _submitDraft();
    }

    final otpResult = draft.otpMethod == RegistrationOtpMethod.phone
        ? await _authRepository.sendPhoneOtp(
            phone: draft.phone,
            shouldCreateUser: true,
          )
        : await _authRepository.sendRegistrationEmailOtp(email: draft.email!);
    if (otpResult.isSuccess) {
      _draftStore.save(draft);
      return const ApiResult.success(null);
    }
    return otpResult;
  }
}
