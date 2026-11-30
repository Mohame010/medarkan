import 'dart:io';
import 'dart:typed_data';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/admin_review/data/admin_review_failure_mapper.dart';
import 'package:medarkan/features/admin_review/data/models/admin_pharmacy_claim_model.dart';
import 'package:medarkan/features/admin_review/data/models/admin_pharmacy_queue_item_model.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminPharmacyReviewRepositoryImpl
    implements AdminPharmacyReviewRepository {
  AdminPharmacyReviewRepositoryImpl({required SupabaseClient client})
    : _client = client;

  static const _bucket = 'pharmacist-verification';
  final SupabaseClient _client;

  @override
  Future<ApiResult<List<AdminPharmacyQueueItem>>> listQueue({
    required int limit,
    DateTime? afterSubmittedAt,
    String? afterId,
  }) async {
    try {
      final data =
          await _client.rpc(
                'admin_list_pharmacy_queue',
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
              (row) => AdminPharmacyQueueItemModel.fromMap(
                row as Map<String, dynamic>,
              ),
            )
            .toList(growable: false),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Pharmacy admin queue load failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<AdminPharmacyClaim>> claim(String requestId) async {
    try {
      final data = await _client.rpc(
        'admin_claim_pharmacy_verification',
        params: {'p_request_id': requestId},
      );
      return ApiResult.success(
        AdminPharmacyClaimModel.fromMap(_singleRow(data)),
      );
    } on PostgrestException catch (error) {
      return ApiResult.failure(mapAdminPostgrestFailure(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'network'));
    } catch (_) {
      AppLogger.error('Pharmacy admin claim failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> release(String requestId) => _voidRpc(
    'admin_release_pharmacy_verification',
    {'p_request_id': requestId},
  );

  @override
  Future<ApiResult<void>> decide({
    required String requestId,
    required AdminDecision decision,
    AdminReviewReason? reason,
  }) => _voidRpc('admin_decide_pharmacy_verification', {
    'p_request_id': requestId,
    'p_decision': decision.code,
    'p_reason_code': reason?.code,
  });

  @override
  Future<ApiResult<Uint8List>> downloadEvidence({
    required AdminPharmacyClaim claim,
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
      AppLogger.error(
        'Pharmacy admin evidence download failed',
        tag: 'AdminReview',
      );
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
      AppLogger.error('Pharmacy admin mutation failed', tag: 'AdminReview');
      return const ApiResult.failure(ServerFailure(message: 'unknown'));
    }
  }

  static Map<String, dynamic> _singleRow(dynamic data) {
    final rows = data as List<dynamic>;
    if (rows.length != 1) throw const FormatException('invalid_response');
    return rows.single as Map<String, dynamic>;
  }
}
