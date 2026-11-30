import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class VerifyEmailOtpUseCase {
  const VerifyEmailOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<AuthUser>> call({
    required String email,
    required String token,
  }) {
    return _repository.verifyEmailOtp(email: email, token: token);
  }
}
