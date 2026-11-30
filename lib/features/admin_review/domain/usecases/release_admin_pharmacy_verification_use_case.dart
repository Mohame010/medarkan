import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';

class ReleaseAdminPharmacyVerificationUseCase {
  const ReleaseAdminPharmacyVerificationUseCase(this._repository);
  final AdminPharmacyReviewRepository _repository;

  Future<ApiResult<void>> call(String requestId) =>
      _repository.release(requestId);
}
