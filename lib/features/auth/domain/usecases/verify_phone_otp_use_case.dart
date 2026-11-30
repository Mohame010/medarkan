import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class VerifyPhoneOtpUseCase {
  const VerifyPhoneOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<AuthUser>> call({
    required String phone,
    required String token,
  }) {
    return _repository.verifyPhoneOtp(phone: phone, token: token);
  }
}
