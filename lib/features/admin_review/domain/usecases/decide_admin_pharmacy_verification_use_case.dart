import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';

class DecideAdminPharmacyVerificationUseCase {
  const DecideAdminPharmacyVerificationUseCase(this._repository);
  final AdminPharmacyReviewRepository _repository;

  Future<ApiResult<void>> call({
    required String requestId,
    required AdminDecision decision,
    AdminReviewReason? reason,
  }) => _repository.decide(
    requestId: requestId,
    decision: decision,
    reason: reason,
  );
}
