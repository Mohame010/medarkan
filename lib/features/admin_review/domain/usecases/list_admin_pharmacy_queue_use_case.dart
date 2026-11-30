import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';

class ListAdminPharmacyQueueUseCase {
  const ListAdminPharmacyQueueUseCase(this._repository);
  final AdminPharmacyReviewRepository _repository;

  Future<ApiResult<List<AdminPharmacyQueueItem>>> call({
    required int limit,
    DateTime? afterSubmittedAt,
    String? afterId,
  }) => _repository.listQueue(
    limit: limit,
    afterSubmittedAt: afterSubmittedAt,
    afterId: afterId,
  );
}
