import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_status.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';

class GetAdminStatusUseCase {
  const GetAdminStatusUseCase(this._repository);
  final AdminReviewRepository _repository;
  Future<ApiResult<AdminStatus>> call() => _repository.getStatus();
}
