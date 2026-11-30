import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_lease_controller.dart';

class AdminReviewSession<TClaim> {
  AdminReviewSession({
    required this.requestId,
    required this.descriptor,
    required Future<ApiResult<TClaim>> Function(String requestId) claim,
    required Future<ApiResult<void>> Function(String requestId) release,
    required Future<ApiResult<void>> Function(
      String requestId,
      AdminDecision decision,
      AdminReviewReason? reason,
    )
    decide,
    required Future<ApiResult<Uint8List>> Function(
      TClaim claim,
      AdminEvidenceSlot slot,
    )
    download,
    required AdminEvidenceHolder evidenceHolder,
    DateTime Function()? now,
  }) : _claim = claim,
       _release = release,
       _decide = decide,
       _download = download,
       evidence = evidenceHolder,
       lease = AdminLeaseController(now: now);

  final String requestId;
  final AdminReviewKindDescriptor descriptor;
  final Future<ApiResult<TClaim>> Function(String) _claim;
  final Future<ApiResult<void>> Function(String) _release;
  final Future<ApiResult<void>> Function(
    String,
    AdminDecision,
    AdminReviewReason?,
  )
  _decide;
  final Future<ApiResult<Uint8List>> Function(TClaim, AdminEvidenceSlot)
  _download;
  final AdminEvidenceHolder evidence;
  final AdminLeaseController lease;
  bool _released = true;
  bool _disposed = false;

  Future<ApiResult<TClaim>> claim() async {
    lease.cancel();
    await evidence.clear();
    final result = await _claim(requestId);
    if (result.isSuccess) {
      _released = false;
      if (_disposed) await release();
    }
    return result;
  }

  Future<ApiResult<Uint8List>> download(TClaim claim, AdminEvidenceSlot slot) =>
      _download(claim, slot);

  List<bool> updateCheck(List<bool> checks, int index, bool value) {
    if (index < 0 || index >= AdminReviewKindDescriptor.checklistCount) {
      return checks;
    }
    return [...checks]..[index] = value;
  }

  Future<ApiResult<void>> decide(
    AdminDecision decision,
    AdminReviewReason? reason,
  ) async {
    final result = await _decide(requestId, decision, reason);
    if (result.isSuccess) {
      _released = true;
      lease.cancel();
      await evidence.clear();
    }
    return result;
  }

  Future<void> release() async {
    lease.cancel();
    await evidence.clear();
    if (!_released) {
      _released = true;
      await _release(requestId);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await release();
  }
}
