import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class ClaimAdminVerificationUseCase {
  const ClaimAdminVerificationUseCase(this._repository);
  final AdminReviewRepository _repository;
  Future<ApiResult<AdminClaim>> call(
    String requestId, {
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) => _repository.claim(requestId, kind: kind);
}
