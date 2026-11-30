import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_media_repository.dart';

class CaptureVerificationPhotoUseCase {
  const CaptureVerificationPhotoUseCase(this._repository);

  final VerificationMediaRepository _repository;

  Future<ApiResult<VerificationSlotFile>> call(
    VerificationEvidenceSlot slot,
    String path,
  ) => _repository.registerCapturedPhoto(slot, path);
}
