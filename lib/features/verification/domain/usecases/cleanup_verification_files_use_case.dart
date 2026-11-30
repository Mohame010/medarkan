import 'package:medarkan/features/verification/domain/repositories/verification_media_repository.dart';

class CleanupVerificationFilesUseCase {
  const CleanupVerificationFilesUseCase(this._repository);

  final VerificationMediaRepository _repository;

  Future<void> call() => _repository.cleanup();
}
