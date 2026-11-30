import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/entities/verification_session.dart';

abstract interface class VerificationRepository {
  Future<ApiResult<VerificationRequest?>> getMyRequest({
    VerificationKind kind = VerificationKind.practitioner,
  });

  Future<ApiResult<VerificationSession>> startVerification({
    required VerificationDocument document,
    required bool consent,
    bool renew = false,
    VerificationKind kind = VerificationKind.practitioner,
  });

  Future<ApiResult<void>> uploadFile({
    required String userId,
    required String uploadBatchId,
    required VerificationSlot slot,
    required String filePath,
  });

  Future<ApiResult<void>> submitVerification(
    String requestId, {
    VerificationKind kind = VerificationKind.practitioner,
  });
  Future<ApiResult<DateTime?>> getConsultantCredentialExpiry();
}
