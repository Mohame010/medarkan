import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class ListAdminQueueUseCase {
  const ListAdminQueueUseCase(this._repository);
  final AdminReviewRepository _repository;
  Future<ApiResult<List<AdminQueueItem>>> call({
    required int limit,
    DateTime? afterSubmittedAt,
    String? afterId,
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) => _repository.listQueue(
    limit: limit,
    afterSubmittedAt: afterSubmittedAt,
    afterId: afterId,
    kind: kind,
  );
}
