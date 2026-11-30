import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/pharmacies/data/models/pharmacy_model.dart';
import 'package:medarkan/features/pharmacies/data/models/pharmacy_verification_request_model.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_input.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  PharmacyRepositoryImpl({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;
  static const _bucket = 'pharmacist-verification';
  static const _pharmacyColumns =
      'id, name, license_holder_name, manager_name, license_number, '
      'governorate_id, address, center_code, area_code, status, location_set, '
      'created_at, updated_at';
  static const _requestColumns =
      'id, pharmacy_id, user_id, applicant_relation, applicant_id_type, '
      'applicant_full_name, status, upload_batch_id, challenge_code, '
      'challenge_expires_at, submitted_at, reason_code, created_at, updated_at';

  @override
  Future<ApiResult<List<Pharmacy>>> listMine() async {
    try {
      final rows = await _client
          .from('pharmacies')
          .select(_pharmacyColumns)
          .order('created_at');
      return ApiResult.success(
        (rows as List<dynamic>)
            .map((row) => PharmacyModel.fromMap(row as Map<String, dynamic>))
            .toList(growable: false),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.error('Pharmacy list failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<Pharmacy?>> getById(String pharmacyId) async {
    if (!isUuid(pharmacyId)) {
      return const ApiResult.failure(
        VerificationFailure(
          message: 'pharmacy_not_found',
          code: 'pharmacy_not_found',
        ),
      );
    }
    try {
      final row = await _client
          .from('pharmacies')
          .select(_pharmacyColumns)
          .eq('id', pharmacyId)
          .maybeSingle();
      return ApiResult.success(row == null ? null : PharmacyModel.fromMap(row));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.error('Pharmacy details failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<PharmacyVerificationRequest?>> getLatestRequest(
    String pharmacyId,
  ) async {
    if (!isUuid(pharmacyId)) {
      return const ApiResult.failure(
        VerificationFailure(
          message: 'pharmacy_not_found',
          code: 'pharmacy_not_found',
        ),
      );
    }
    try {
      final row = await _client
          .from('pharmacy_verification_requests')
          .select(_requestColumns)
          .eq('pharmacy_id', pharmacyId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return ApiResult.success(
        row == null ? null : PharmacyVerificationRequestModel.fromMap(row),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.error('Pharmacy request load failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<String>> add(PharmacyInput input) async {
    try {
      final id = await _client.rpc<String>(
        'add_pharmacy',
        params: _input(input),
      );
      return ApiResult.success(id);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.error('Add pharmacy failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> update(String pharmacyId, PharmacyInput input) async {
    if (!isUuid(pharmacyId)) return _notFound();
    try {
      await _client.rpc<void>(
        'update_pharmacy_details',
        params: {'p_pharmacy_id': pharmacyId, ..._input(input)},
      );
      return const ApiResult.success(null);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.error('Update pharmacy failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> setLocation({
    required String pharmacyId,
    required double latitude,
    required double longitude,
  }) async {
    if (!isUuid(pharmacyId)) return _notFound();
    try {
      await _client.rpc<void>(
        'set_pharmacy_location',
        params: {
          'p_pharmacy_id': pharmacyId,
          'p_lat': latitude,
          'p_lng': longitude,
        },
      );
      return const ApiResult.success(null);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (_) {
      AppLogger.error('Set pharmacy location failed');
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<PharmacyVerificationSession>> startVerification({
    required String pharmacyId,
    required PharmacyApplicantRelation relation,
    required PharmacyApplicantIdType idType,
    required String applicantFullName,
    required bool consent,
    required bool renew,
  }) async {
    if (!isUuid(pharmacyId)) return _notFound();
    try {
      final response = await _client.rpc(
        'start_pharmacy_verification',
        params: {
          'p_pharmacy_id': pharmacyId,
          'p_applicant_relation': relation.code,
          'p_applicant_id_type': idType.code,
          'p_applicant_full_name': applicantFullName,
          'p_consent': consent,
          'p_renew': renew,
        },
      );
      final row = (response as List<dynamic>).single as Map<String, dynamic>;
      return ApiResult.success(
        PharmacyVerificationSession(
          requestId: row['request_id'] as String,
          challengeCode: row['challenge_code'] as String,
          challengeExpiresAt: DateTime.parse(
            row['challenge_expires_at'] as String,
          ),
          uploadBatchId: row['upload_batch_id'] as String,
        ),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.error('Start pharmacy verification failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> uploadEvidence({
    required String uploadBatchId,
    required PharmacyEvidenceSlot slot,
    required String filePath,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return const ApiResult.failure(
        VerificationFailure(message: 'unauthorized', code: 'unauthorized'),
      );
    }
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
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on StorageException catch (error) {
      final duplicate =
          error.statusCode == '409' ||
          error.message.toLowerCase().contains('already exists');
      final code = duplicate
          ? 'already_exists'
          : error.statusCode == '403'
          ? 'storage_forbidden'
          : 'storage_error';
      return ApiResult.failure(StorageFailure(message: code, code: code));
    } catch (error) {
      AppLogger.error('Pharmacy evidence upload failed', error: error);
      return const ApiResult.failure(
        StorageFailure(message: 'storage_error', code: 'storage_error'),
      );
    }
  }

  @override
  Future<ApiResult<void>> submitVerification(String requestId) async {
    if (!isUuid(requestId)) return _notFound(code: 'request_not_found');
    try {
      await _client.rpc<void>(
        'submit_pharmacy_verification',
        params: {'p_request_id': requestId},
      );

      return const ApiResult.success(null);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      AppLogger.debug('error ${error.message.toString()}');
      return ApiResult.failure(_failure(error));
    } catch (error) {
      AppLogger.debug('error $error');

      AppLogger.error('Submit pharmacy verification failed', error: error);
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  static Map<String, Object> _input(PharmacyInput value) => {
    'p_name': value.name,
    'p_license_holder_name': value.licenseHolderName,
    'p_manager_name': value.managerName,
    'p_license_number': value.licenseNumber,
    'p_governorate_id': value.governorateId,
    'p_address': value.address,
  };

  static VerificationFailure _failure(PostgrestException error) {
    const known = {
      'unauthorized',
      'profile_missing',
      'wrong_role',
      'pharmacy_not_found',
      'pharmacy_locked',
      'location_locked',
      'invalid_location',
      'too_many_pharmacies',
      'duplicate_pharmacy',
      'consent_required',
      'invalid_applicant_relation',
      'invalid_id_type',
      'invalid_name',
      'invalid_license',
      'invalid_address',
      'unknown_reference',
      'request_pending',
      'already_verified',
      'request_not_found',
      'invalid_state',
      'challenge_expired',
      'missing_files',
      'too_many_attempts',
    };
    final code = known.contains(error.message) ? error.message : 'unknown';
    return VerificationFailure(message: code, code: code);
  }

  static ApiResult<T> _notFound<T>({String code = 'pharmacy_not_found'}) =>
      ApiResult.failure(VerificationFailure(message: code, code: code));
}
