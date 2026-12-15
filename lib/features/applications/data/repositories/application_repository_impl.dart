import 'dart:async';
import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/applications/data/models/application_models.dart';
import 'package:medarkan/features/applications/data/repositories/application_repository_contract.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/repositories/application_repository.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  ApplicationRepositoryImpl({required SupabaseClient client})
    : _client = client;
  final SupabaseClient _client;

  @override
  Future<ApiResult<ApplicationEntitlements>> getEntitlements() async {
    try {
      final rows = await _client.rpc<List<dynamic>>(getMyEntitlementsRpcName);
      if (rows.isEmpty) return _known('unauthorized');
      return ApiResult.success(
        ApplicationModels.entitlement(rows.first as Map<String, dynamic>),
      );
    } catch (error, stackTrace) {
      return _failure(
        'Loading application entitlements failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<ApiResult<String>> apply({
    required String jobId,
    required bool consentShare,
    String? contactPhone,
    String? cvUrl,
    List<JobQuestionAnswer> answers = const [],
  }) async {
    if (!isUuid(jobId)) return _known('job_not_found');
    try {
      final id = await _client.rpc<String>(
        applyToJobRpcName,
        params: {
          'p_job_id': jobId,
          'p_consent_share': consentShare,
          'p_contact_phone': _nullIfBlank(contactPhone),
          'p_cv_url': _nullIfBlank(cvUrl),
          'p_answers': [
            for (final answer in answers)
              {
                'question_id': answer.questionId,
                'question': answer.question,
                'answer': answer.answer,
              },
          ],
        },
      );
      return ApiResult.success(id);
    } catch (error, stackTrace) {
      return _failure('Applying to job failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<void>> withdraw(String applicationId) async {
    if (!isUuid(applicationId)) return _known('application_not_found');
    try {
      await _client.rpc<void>(
        withdrawApplicationRpcName,
        params: {'p_application_id': applicationId},
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return _failure('Withdrawing application failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<String?>> getOwnerCv(String applicationId) async {
    if (!isUuid(applicationId)) return _known('application_not_found');
    try {
      final cv = await _client.rpc<String?>(
        'get_owner_application_cv',
        params: {'p_application_id': applicationId},
      );
      return ApiResult.success(cv);
    } catch (error, stackTrace) {
      return _failure('Loading applicant CV failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<MyApplicationPage>> listMine({
    String? status,
    ApplicationCursor? after,
  }) async {
    if (!_validCursor(after) || !_validStatus(status)) {
      return _known('invalid_filter');
    }
    try {
      final rows = await _client.rpc<List<dynamic>>(
        myApplicationsRpcName,
        params: buildMyApplicationsParameters(status: status, after: after),
      );
      final items = rows
          .take(applicationPageSize)
          .map((row) => ApplicationModels.mine(row as Map<String, dynamic>))
          .toList(growable: false);
      return ApiResult.success(
        MyApplicationPage(items: items, nextCursor: _cursor(rows, items)),
      );
    } catch (error, stackTrace) {
      return _failure('Loading my applications failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<Map<String, MyApplication>>> getMineForJobs(
    List<String> jobIds,
  ) async {
    if (jobIds.isEmpty) return const ApiResult.success({});
    if (jobIds.any((id) => !isUuid(id))) {
      return _known('invalid_filter');
    }
    try {
      final uniqueIds = jobIds.toSet().toList(growable: false);
      final applications = <String, MyApplication>{};
      for (var start = 0; start < uniqueIds.length; start += 50) {
        final end = (start + 50).clamp(0, uniqueIds.length);
        final rows = await _client.rpc<List<dynamic>>(
          myApplicationsForJobsRpcName,
          params: {'p_job_ids': uniqueIds.sublist(start, end)},
        );
        for (final row in rows) {
          final item = ApplicationModels.mine(row as Map<String, dynamic>);
          applications[item.jobId] = item;
        }
      }
      return ApiResult.success(applications);
    } catch (error, stackTrace) {
      return _failure(
        'Loading application states for jobs failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<ApiResult<OwnerApplicationPage>> listForJob({
    required String jobId,
    String? status,
    ApplicationCursor? after,
  }) async {
    if (!isUuid(jobId)) return _known('job_not_found');
    if (!_validCursor(after) || !_validStatus(status)) {
      return _known('invalid_filter');
    }
    try {
      final rows = await _client.rpc<List<dynamic>>(
        ownerListApplicationsRpcName,
        params: buildOwnerApplicationsParameters(
          jobId: jobId,
          status: status,
          after: after,
        ),
      );
      final items = rows
          .take(applicationPageSize)
          .map((row) => ApplicationModels.owner(row as Map<String, dynamic>))
          .toList(growable: false);
      return ApiResult.success(
        OwnerApplicationPage(items: items, nextCursor: _cursor(rows, items)),
      );
    } catch (error, stackTrace) {
      return _failure('Loading job applications failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<OwnerApplicationPage>> listForOwner({
    OwnerApplicationsSort sort = OwnerApplicationsSort.newest,
    ApplicationCursor? after,
  }) async {
    if (!_validCursor(after)) return _known('invalid_filter');
    try {
      final rows = await _client.rpc<List<dynamic>>(
        ownerListAllApplicationsRpcName,
        params: {
          'p_sort': sort.name,
          'p_limit': applicationPageSize + 1,
          'p_after_created_at': after?.createdAtRaw,
          'p_after_id': after?.id,
        },
      );
      final items = rows
          .take(applicationPageSize)
          .map((row) => ApplicationModels.owner(row as Map<String, dynamic>))
          .toList(growable: false);
      return ApiResult.success(
        OwnerApplicationPage(items: items, nextCursor: _cursor(rows, items)),
      );
    } catch (error, stackTrace) {
      return _failure('Loading owner applications failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<void>> setOwnerStatus({
    required String applicationId,
    required String status,
  }) async {
    if (!isUuid(applicationId)) return _known('application_not_found');
    if (!ApplicationStatuses.ownerTargets.contains(status)) {
      return _known('invalid_status');
    }
    try {
      await _client.rpc<void>(
        ownerSetApplicationStatusRpcName,
        params: {'p_application_id': applicationId, 'p_status': status},
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return _failure('Changing application status failed', error, stackTrace);
    }
  }

  static bool _validCursor(ApplicationCursor? cursor) =>
      cursor == null || isUuid(cursor.id);
  static bool _validStatus(String? status) =>
      status == null || ApplicationStatuses.values.contains(status);
  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static ApplicationCursor? _cursor<T>(List<dynamic> rows, List<T> items) {
    if (rows.length <= applicationPageSize || items.isEmpty) return null;
    final last = items.last;
    if (last is MyApplication) {
      return ApplicationCursor(createdAtRaw: last.createdAtRaw, id: last.id);
    }
    final owner = last as OwnerApplication;
    return ApplicationCursor(createdAtRaw: owner.createdAtRaw, id: owner.id);
  }

  static ApiResult<T> _known<T>(String code) =>
      ApiResult.failure(VerificationFailure(message: code, code: code));

  static ApiResult<T> _failure<T>(
    String logMessage,
    Object error,
    StackTrace stackTrace,
  ) {
    if (_isNetworkError(error)) {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    }
    if (error is PostgrestException) {
      return _known(applicationFailureCode(error.message));
    }
    AppLogger.error(logMessage, error: error, stackTrace: stackTrace);
    return const ApiResult.failure(UnknownFailure(code: 'unknown'));
  }

  static bool _isNetworkError(Object error) {
    if (error is SocketException ||
        error is HttpException ||
        error is HandshakeException ||
        error is TimeoutException) {
      return true;
    }
    final message = error.toString().toLowerCase();
    return message.contains('clientexception') ||
        message.contains('connection reset') ||
        message.contains('connection closed') ||
        message.contains('failed host lookup') ||
        message.contains('network is unreachable');
  }
}
