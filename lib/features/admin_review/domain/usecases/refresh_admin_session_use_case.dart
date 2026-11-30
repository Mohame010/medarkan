import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_mfa_repository.dart';

class RefreshAdminSessionUseCase {
  const RefreshAdminSessionUseCase(this._repository);
  final AdminMfaRepository _repository;
  Future<ApiResult<void>> call() => _repository.refreshSession();
}
