import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';

class DownloadAdminPharmacyEvidenceUseCase {
  const DownloadAdminPharmacyEvidenceUseCase(this._repository);
  final AdminPharmacyReviewRepository _repository;

  Future<ApiResult<Uint8List>> call({
    required AdminPharmacyClaim claim,
    required AdminEvidenceSlot slot,
  }) => _repository.downloadEvidence(claim: claim, slot: slot);
}
