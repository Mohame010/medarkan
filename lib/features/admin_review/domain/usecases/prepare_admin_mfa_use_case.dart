import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_mfa_preparation.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_mfa_repository.dart';

class PrepareAdminMfaUseCase {
  const PrepareAdminMfaUseCase(this._repository);
  final AdminMfaRepository _repository;
  Future<ApiResult<AdminMfaPreparation>> call() => _repository.prepare();
}
