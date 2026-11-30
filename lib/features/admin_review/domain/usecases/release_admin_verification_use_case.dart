import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class ReleaseAdminVerificationUseCase {
  const ReleaseAdminVerificationUseCase(this._repository);
  final AdminReviewRepository _repository;
  Future<ApiResult<void>> call(
    String requestId, {
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) => _repository.release(requestId, kind: kind);
}
