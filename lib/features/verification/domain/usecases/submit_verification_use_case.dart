import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_repository.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

class SubmitVerificationUseCase {
  const SubmitVerificationUseCase(this._repository);

  final VerificationRepository _repository;

  Future<ApiResult<void>> call(
    String requestId, {
    VerificationKind kind = VerificationKind.practitioner,
  }) => _repository.submitVerification(requestId, kind: kind);
}
