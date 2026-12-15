import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/entities/otp_availability.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class GetOtpAvailabilityUseCase {
  const GetOtpAvailabilityUseCase(this._repository);
  final AuthRepository _repository;
  Future<ApiResult<OtpAvailability>> call() => _repository.otpAvailability();
}
