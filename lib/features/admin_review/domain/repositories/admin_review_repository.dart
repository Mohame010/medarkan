import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_status.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

abstract interface class AdminReviewRepository {
  Future<ApiResult<AdminStatus>> getStatus();
  Future<ApiResult<List<AdminQueueItem>>> listQueue({
    required int limit,
    DateTime? afterSubmittedAt,
    String? afterId,
    AdminReviewKind kind = AdminReviewKind.practitioner,
  });
  Future<ApiResult<AdminClaim>> claim(
    String requestId, {
    AdminReviewKind kind = AdminReviewKind.practitioner,
  });
  Future<ApiResult<void>> release(
    String requestId, {
    AdminReviewKind kind = AdminReviewKind.practitioner,
  });
  Future<ApiResult<void>> decide({
    required String requestId,
    required AdminDecision decision,
    AdminReviewReason? reason,
    AdminReviewKind kind = AdminReviewKind.practitioner,
  });
  Future<ApiResult<Uint8List>> downloadEvidence({
    required AdminClaim claim,
    required AdminEvidenceSlot slot,
  });
}
