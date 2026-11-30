import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';

abstract interface class VerificationMediaRepository {
  Future<ApiResult<VerificationSlotFile>> registerCapturedPhoto(
    VerificationEvidenceSlot slot,
    String path,
  );

  Future<ApiResult<VerificationSlotFile>> prepareForUpload(
    VerificationSlotFile file,
  );

  Future<void> cleanup();

  Future<void> cleanupAtStartup();
}
