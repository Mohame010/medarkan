import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_mfa_repository.dart';

class CleanupAdminMfaUseCase {
  const CleanupAdminMfaUseCase(this._repository);
  final AdminMfaRepository _repository;
  Future<ApiResult<void>> call(String factorId) =>
      _repository.cleanup(factorId);
}
