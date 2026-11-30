import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_mfa_preparation.dart';

abstract interface class AdminMfaRepository {
  Future<ApiResult<AdminMfaPreparation>> prepare();
  Future<ApiResult<void>> verify({
    required String factorId,
    required String code,
  });
  Future<ApiResult<void>> cleanup(String factorId);
  Future<ApiResult<void>> refreshSession();
}
