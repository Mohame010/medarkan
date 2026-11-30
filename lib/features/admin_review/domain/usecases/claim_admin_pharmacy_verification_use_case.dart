import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';

class ClaimAdminPharmacyVerificationUseCase {
  const ClaimAdminPharmacyVerificationUseCase(this._repository);
  final AdminPharmacyReviewRepository _repository;

  Future<ApiResult<AdminPharmacyClaim>> call(String requestId) =>
      _repository.claim(requestId);
}
