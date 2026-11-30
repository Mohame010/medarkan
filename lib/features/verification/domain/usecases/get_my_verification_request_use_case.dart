import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_repository.dart';

class GetMyVerificationRequestUseCase {
  const GetMyVerificationRequestUseCase(this._repository);

  final VerificationRepository _repository;

  Future<ApiResult<VerificationRequest?>> call({
    VerificationKind kind = VerificationKind.practitioner,
  }) => _repository.getMyRequest(kind: kind);

  Future<ApiResult<DateTime?>> consultantCredentialExpiry() =>
      _repository.getConsultantCredentialExpiry();
}
