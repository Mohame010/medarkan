import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/verification/data/models/verification_request_model.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/entities/verification_session.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerificationRepositoryImpl implements VerificationRepository {
  VerificationRepositoryImpl({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;
  static const _bucket = 'pharmacist-verification';
  static const _requestColumns =
      'id, user_id, kind, document_type, status, registration_number, branch_id, '
      'claimed_expiry_date, upload_batch_id, challenge_code, challenge_expires_at, '
      'submitted_at, reason_code, created_at, updated_at';
  static const _consultantRequestColumns =
      'id, user_id, status, request_purpose, bar_registration_number, '
      'bar_branch_id, bar_grade, bar_first_registration_year, proof_year, '
      'upload_batch_id, challenge_code, challenge_expires_at, submitted_at, '
      'reason_code, created_at, updated_at';

  @override
  Future<ApiResult<VerificationRequest?>> getMyRequest({
    VerificationKind kind = VerificationKind.practitioner,
  }) async {
    try {
      final data = await _client
          .from(kind == VerificationKind.consultant
              ? 'consultant_verification_requests'
              : 'verification_requests')
          .select(kind == VerificationKind.consultant
              ? _consultantRequestColumns
              : _requestColumns)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return ApiResult.success(
        data == null
            ? null
            : kind == VerificationKind.consultant
            ? VerificationRequestModel.fromConsultantMap(data)
            : VerificationRequestModel.fromMap(data),
      );
    } on PostgrestException catch (e) {
      return ApiResult.failure(_mapPostgrest(e));
    } on SocketException catch (e) {
      AppLogger.warning('Verification request network failure', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Verification request load failed', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<VerificationSession>> startVerification({
    required VerificationDocument document,
    required bool consent,
    bool renew = false,
    VerificationKind kind = VerificationKind.practitioner,
  }) async {
    try {
      final response = await _client.rpc(
        kind == VerificationKind.consultant
            ? 'start_consultant_verification'
            : 'start_verification',
        params: kind == VerificationKind.consultant
            ? {
                'p_proof_year': document.claimedExpiryYear,
                'p_consent': consent,
                'p_renew': renew,
              }
            : {
          'p_document_type': document.type.code,
          'p_registration_number': document.registrationNumber,
          'p_branch_id': document.branchId,
          'p_claimed_expiry_date': _dateValue(document.claimedExpiryDate),
          'p_claimed_expiry_year': document.claimedExpiryYear,
          'p_consent': consent,
          'p_renew': renew,
              },
      );
      final row = (response as List<dynamic>).single as Map<String, dynamic>;
      return ApiResult.success(
        VerificationSession(
          requestId: row['request_id'] as String,
          document: document,
          challengeCode: row['challenge_code'] as String,
          challengeExpiresAt: DateTime.parse(
            row['challenge_expires_at'] as String,
          ),
          uploadBatchId: row['upload_batch_id'] as String,
        ),
      );
    } on PostgrestException catch (e) {
      final failure = _mapPostgrest(e);
      return ApiResult.failure(failure);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Verification start failed', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> uploadFile({
    required String userId,
    required String uploadBatchId,
    required VerificationSlot slot,
    required String filePath,
  }) async {
    final path = buildVerificationUploadPath(
      userId: userId,
      uploadBatchId: uploadBatchId,
      fileName: slot.fileName,
    );
    try {
      await _client.storage
          .from(_bucket)
          .upload(
            path,
            File(filePath),
            fileOptions: const FileOptions(
              upsert: false,
              contentType: 'image/jpeg',
            ),
          );
      return const ApiResult.success(null);
    } on StorageException catch (e) {
      AppLogger.debug(
        'verification upload rejected: httpStatus=${e.statusCode ?? 'none'}, '
        'storageError=${e.error ?? 'none'}',
        tag: 'VerificationRepository',
      );
      final code =
          e.statusCode == '409' ||
              e.message.toLowerCase().contains('already exists')
          ? 'already_exists'
          : e.statusCode == '403'
          ? 'storage_forbidden'
          : e.statusCode;
      return ApiResult.failure(
        StorageFailure(message: code ?? 'storage_error', code: code),
      );
    } on SocketException catch (e) {
      AppLogger.warning('Verification upload network failure', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Verification upload failed', error: e);
      return const ApiResult.failure(StorageFailure(message: 'storage_error'));
    }
  }

  @override
  Future<ApiResult<void>> submitVerification(
    String requestId, {
    VerificationKind kind = VerificationKind.practitioner,
  }) async {
    try {
      await _client.rpc(
        kind == VerificationKind.consultant
            ? 'submit_consultant_verification'
            : 'submit_verification',
        params: {'p_request_id': requestId},
      );
      return const ApiResult.success(null);
    } on PostgrestException catch (e) {
      return ApiResult.failure(_mapPostgrest(e));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Verification submission failed', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<DateTime?>> getConsultantCredentialExpiry() async {
    try {
      final row = await _client
          .from('consultant_credentials')
          .select('expires_on')
          .maybeSingle();
      final value = row?['expires_on'] as String?;
      return ApiResult.success(value == null ? null : DateTime.parse(value));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_mapPostgrest(error));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  static String? _dateValue(DateTime? value) =>
      value?.toIso8601String().substring(0, 10);

  static VerificationFailure _mapPostgrest(PostgrestException error) {
    const codes = {
      'unauthorized',
      'profile_missing',
      'wrong_role',
      'consent_required',
      'invalid_document_type',
      'invalid_registration_number',
      'unknown_reference',
      'invalid_expiry',
      'request_pending',
      'already_verified',
      'request_not_found',
      'invalid_state',
      'challenge_expired',
      'missing_files',
      'too_many_attempts',
      'invalid_proof_year',
      'renewal_not_available',
    };
    final code = codes.contains(error.message) ? error.message : error.code;
    return VerificationFailure(message: code ?? 'unknown', code: code);
  }
}
