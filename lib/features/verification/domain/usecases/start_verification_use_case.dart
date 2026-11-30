import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_session.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_repository.dart';

class StartVerificationUseCase {
  const StartVerificationUseCase(this._repository);

  final VerificationRepository _repository;

  Future<ApiResult<VerificationSession>> call({
    required VerificationDocument document,
    required bool consent,
    bool renew = false,
    VerificationKind kind = VerificationKind.practitioner,
  }) => _repository.startVerification(
    document: document,
    consent: consent,
    renew: renew,
    kind: kind,
  );
}
