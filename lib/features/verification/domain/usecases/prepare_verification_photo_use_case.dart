import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_media_repository.dart';

class PrepareVerificationPhotoUseCase {
  const PrepareVerificationPhotoUseCase(this._repository);

  final VerificationMediaRepository _repository;

  Future<ApiResult<VerificationSlotFile>> call(VerificationSlotFile file) =>
      _repository.prepareForUpload(file);
}
