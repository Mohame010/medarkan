import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class DecideAdminVerificationUseCase {
  const DecideAdminVerificationUseCase(this._repository);
  final AdminReviewRepository _repository;
  Future<ApiResult<void>> call({
    required String requestId,
    required AdminDecision decision,
    AdminReviewReason? reason,
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) => _repository.decide(
    requestId: requestId,
    decision: decision,
    reason: reason,
    kind: kind,
  );
}
