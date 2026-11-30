import 'dart:io';
import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/admin_review/data/admin_review_failure_mapper.dart';
import 'package:medarkan/features/admin_review/data/models/admin_claim_model.dart';
import 'package:medarkan/features/admin_review/data/models/admin_queue_item_model.dart';
import 'package:medarkan/features/admin_review/data/models/admin_status_model.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_status.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminReviewRepositoryImpl implements AdminReviewRepository {
  AdminReviewRepositoryImpl({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;
  static const _bucket = 'pharmacist-verification';

  @override
  Future<ApiResult<AdminStatus>> getStatus() async {
    try {
      final data = await _client.rpc('get_my_admin_status');
      return ApiResult.success(AdminStatusModel.fromMap(_singleRow(data)));
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin status load failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<List<AdminQueueItem>>> listQueue({
    required int limit,
    DateTime? afterSubmittedAt,
    String? afterId,
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) async {
    try {
      final data =
          await _client.rpc(
                kind == AdminReviewKind.consultant
                    ? 'admin_list_consultant_queue'
                    : 'admin_list_verification_queue',
                params: {
                  'p_limit': limit,
                  'p_after_submitted_at': afterSubmittedAt
                      ?.toUtc()
                      .toIso8601String(),
                  'p_after_id': afterId,
                },
              )
              as List<dynamic>;
      return ApiResult.success(
        data
            .map(
              (row) => AdminQueueItemModel.fromMap(
                kind == AdminReviewKind.consultant
                    ? _normalizeConsultantQueue(row as Map<String, dynamic>)
                    : row as Map<String, dynamic>,
              ),
            )
            .toList(growable: false),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin queue load failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<AdminClaim>> claim(
    String requestId, {
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) async {
    try {
      final data = await _client.rpc(
        kind == AdminReviewKind.consultant
            ? 'admin_claim_consultant_verification'
            : 'admin_claim_verification',
        params: {'p_request_id': requestId},
      );
      final row = _singleRow(data);
      return ApiResult.success(
        AdminClaimModel.fromMap(
          kind == AdminReviewKind.consultant
              ? _normalizeConsultantClaim(row)
              : row,
        ),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin claim failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> release(
    String requestId, {
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) => _voidRpc(
    kind == AdminReviewKind.consultant
        ? 'admin_release_consultant_verification'
        : 'admin_release_verification',
    {'p_request_id': requestId},
  );

  @override
  Future<ApiResult<void>> decide({
    required String requestId,
    required AdminDecision decision,
    AdminReviewReason? reason,
    AdminReviewKind kind = AdminReviewKind.practitioner,
  }) => _voidRpc(
    kind == AdminReviewKind.consultant
        ? 'admin_decide_consultant_verification'
        : 'admin_decide_verification',
    {
      'p_request_id': requestId,
      'p_decision': decision.code,
      'p_reason_code': reason?.code,
    },
  );

  @override
  Future<ApiResult<Uint8List>> downloadEvidence({
    required AdminClaim claim,
    required AdminEvidenceSlot slot,
  }) async {
    try {
      final path = buildVerificationUploadPath(
        userId: claim.userId,
        uploadBatchId: claim.uploadBatchId,
        fileName: slot.fileName,
      );
      final bytes = await _client.storage.from(_bucket).download(path);
      return ApiResult.success(bytes);
    } on FormatException {
      return const ApiResult.failure(StorageFailure(message: 'storage_error'));
    } on StorageException catch (error) {
      final code = error.statusCode == '403' ? 'forbidden' : 'storage_error';
      return ApiResult.failure(StorageFailure(message: code, code: code));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin evidence download failed', tag: 'AdminReview');
      return const ApiResult.failure(StorageFailure(message: 'storage_error'));
    }
  }

  Future<ApiResult<void>> _voidRpc(
    String function,
    Map<String, dynamic> params,
  ) async {
    try {
      await _client.rpc(function, params: params);
      return const ApiResult.success(null);
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Admin mutation failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  static Map<String, dynamic> _singleRow(dynamic data) {
    final rows = data as List<dynamic>;
    if (rows.length != 1) throw const FormatException('invalid_response');
    return rows.single as Map<String, dynamic>;
  }

  static Map<String, dynamic> _normalizeConsultantQueue(
    Map<String, dynamic> row,
  ) => {
    ...row,
    'kind': 'legal_consultant',
    'document_type': 'consultant_bar',
    'registration_number': row['bar_registration_number'],
    'branch_name_ar': row['bar_branch_name_ar'],
    'branch_name_en': row['bar_branch_name_en'],
    'claimed_expiry_date': '${row['proof_year']}-12-31',
  };

  static Map<String, dynamic> _normalizeConsultantClaim(
    Map<String, dynamic> row,
  ) => {
    ...row,
    'kind': 'legal_consultant',
    'document_type': 'consultant_bar',
    'registration_number': row['bar_registration_number'],
    'branch_id': row['bar_branch_id'],
    'claimed_expiry_date': '${row['proof_year']}-12-31',
  };
}
