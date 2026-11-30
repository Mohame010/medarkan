import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class SendPhoneOtpUseCase {
  const SendPhoneOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call({
    required String phone,
    bool shouldCreateUser = false,
    bool isResend = false,
  }) {
    return _repository.sendPhoneOtp(
      phone: phone,
      shouldCreateUser: shouldCreateUser,
      isResend: isResend,
    );
  }
}
