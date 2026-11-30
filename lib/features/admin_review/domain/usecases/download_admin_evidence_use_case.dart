import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';

class DownloadAdminEvidenceUseCase {
  const DownloadAdminEvidenceUseCase(this._repository);
  final AdminReviewRepository _repository;
  Future<ApiResult<Uint8List>> call({
    required AdminClaim claim,
    required AdminEvidenceSlot slot,
  }) => _repository.downloadEvidence(claim: claim, slot: slot);
}
