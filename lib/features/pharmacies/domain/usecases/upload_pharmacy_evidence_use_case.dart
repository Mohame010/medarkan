import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';

class UploadPharmacyEvidenceUseCase {
  const UploadPharmacyEvidenceUseCase(this._repository);
  final PharmacyRepository _repository;

  Future<ApiResult<void>> call({
    required String uploadBatchId,
    required PharmacyEvidenceSlot slot,
    required String filePath,
  }) => _repository.uploadEvidence(
    uploadBatchId: uploadBatchId,
    slot: slot,
    filePath: filePath,
  );
}
