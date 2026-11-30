import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_mfa_repository.dart';

class VerifyAdminMfaUseCase {
  const VerifyAdminMfaUseCase(this._repository);
  final AdminMfaRepository _repository;
  Future<ApiResult<void>> call({
    required String factorId,
    required String code,
  }) => _repository.verify(factorId: factorId, code: code);
}
