import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class SubmitPharmacyVerificationUseCase {
  const SubmitPharmacyVerificationUseCase(this._repository);
  final PharmacyRepository _repository;
  Future<ApiResult<void>> call(String requestId) =>
      _repository.submitVerification(requestId);
}
