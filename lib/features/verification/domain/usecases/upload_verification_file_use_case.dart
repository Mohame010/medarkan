import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_repository.dart';

class UploadVerificationFileUseCase {
  const UploadVerificationFileUseCase(this._repository);

  final VerificationRepository _repository;

  Future<ApiResult<void>> call({
    required String userId,
    required String uploadBatchId,
    required VerificationSlot slot,
    required String filePath,
  }) => _repository.uploadFile(
    userId: userId,
    uploadBatchId: uploadBatchId,
    slot: slot,
    filePath: filePath,
  );
}
