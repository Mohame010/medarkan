import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class SendEmailOtpUseCase {
  const SendEmailOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call({required String email}) {
    return _repository.sendEmailOtp(email: email);
  }
}
