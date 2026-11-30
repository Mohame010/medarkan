import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';

abstract interface class AdminPharmacyReviewRepository {
  Future<ApiResult<List<AdminPharmacyQueueItem>>> listQueue({
    required int limit,
    DateTime? afterSubmittedAt,
    String? afterId,
  });
  Future<ApiResult<AdminPharmacyClaim>> claim(String requestId);
  Future<ApiResult<void>> release(String requestId);
  Future<ApiResult<void>> decide({
    required String requestId,
    required AdminDecision decision,
    AdminReviewReason? reason,
  });
  Future<ApiResult<Uint8List>> downloadEvidence({
    required AdminPharmacyClaim claim,
    required AdminEvidenceSlot slot,
  });
}
