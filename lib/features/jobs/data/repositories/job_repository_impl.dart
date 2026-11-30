import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/jobs/data/models/job_model.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/job_draft.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/jobs/domain/repositories/job_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String buildOwnerJobCursorFilter(JobCursor cursor) =>
    'created_at.lt.${cursor.createdAtRaw},and(created_at.eq.${cursor.createdAtRaw},id.lt.${cursor.id})';

String jobFailureCode(String serverMessage) {
  const known = {
    'unauthorized',
    'profile_missing',
    'wrong_role',
    'pharmacy_not_found',
    'pharmacy_not_verified',
    'pharmacy_location_required',
    'invalid_title',
    'invalid_description',
    'invalid_area',
    'contact_info_not_allowed',
    'invalid_salary',
    'invalid_target_role',
    'invalid_employment_type',
    'invalid_duration',
    'unknown_reference',
    'too_many_open_jobs',
    'too_many_jobs_today',
    'job_not_found',
    'invalid_state',
    'invalid_filter',
    'invalid_location_details',
    'invalid_questions',
  };
  return known.contains(serverMessage) ? serverMessage : 'unknown';
}

class JobRepositoryImpl implements JobRepository {
  JobRepositoryImpl({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;
  static const _listColumns =
      'id,pharmacy_id,title,target_role,employment_type,'
      'governorate_id,area,salary_min_piasters,salary_max_piasters,'
      'center_code,area_code,street_or_neighborhood,questions,'
      'salary_period,housing_provided,transport_allowance,status,expires_at,'
      'created_at,updated_at,pharmacies!inner(name,status,location_set)';
  static const _detailColumns =
      'id,pharmacy_id,title,description,target_role,employment_type,'
      'governorate_id,area,salary_min_piasters,salary_max_piasters,'
      'center_code,area_code,street_or_neighborhood,questions,'
      'salary_period,housing_provided,transport_allowance,status,expires_at,'
      'created_at,updated_at,pharmacies!inner(name,status,location_set)';

  @override
  Future<ApiResult<JobPage>> listMine({
    required JobListFilter filter,
    required DateTime now,
    String? pharmacyId,
    JobCursor? after,
    int limit = 20,
  }) async {
    if (pharmacyId != null && !isUuid(pharmacyId)) return _notFound();
    if (after != null && !isUuid(after.id)) return _invalidFilter();
    try {
      dynamic query = _client.from('jobs').select(_listColumns);
      if (pharmacyId != null) query = query.eq('pharmacy_id', pharmacyId);
      final nowText = now.toUtc().toIso8601String();
      query = switch (filter) {
        JobListFilter.open =>
          query.eq('status', 'open').gt('expires_at', nowText),
        JobListFilter.closed => query.eq('status', 'closed'),
        JobListFilter.expired =>
          query.eq('status', 'open').lte('expires_at', nowText),
        JobListFilter.all => query,
      };
      if (after != null) {
        query = query.or(buildOwnerJobCursorFilter(after));
      }
      final rows =
          await query
                  .order('created_at', ascending: false)
                  .order('id', ascending: false)
                  .limit(limit + 1)
              as List<dynamic>;
      final hasMore = rows.length > limit;
      final visibleRows = hasMore ? rows.take(limit) : rows;
      final items = visibleRows
          .map((row) => JobModel.fromMap(row as Map<String, dynamic>))
          .toList(growable: false);
      final last = items.isEmpty ? null : items.last;
      return ApiResult.success(
        JobPage(
          items: items,
          nextCursor: hasMore && last != null
              ? JobCursor(createdAtRaw: last.createdAtRaw, id: last.id)
              : null,
        ),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Owner job list failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<Job?>> getById(String jobId) async {
    if (!isUuid(jobId)) return _notFound();
    try {
      final row = await _client
          .from('jobs')
          .select(_detailColumns)
          .eq('id', jobId)
          .maybeSingle();
      return ApiResult.success(row == null ? null : JobModel.fromMap(row));
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Owner job load failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<String>> create(JobDraft draft, int durationDays) async {
    try {
      final id = await _client.rpc<String>(
        'create_job',
        params: {
          'p_pharmacy_id': draft.pharmacyId,
          ..._contentPayload(draft),
          'p_duration_days': durationDays,
        },
      );
      return ApiResult.success(id);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Create job failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<void>> update(String jobId, JobDraft draft) =>
      _mutate('update_job', {'p_job_id': jobId, ..._contentPayload(draft)});

  @override
  Future<ApiResult<void>> close(String jobId) =>
      _mutate('close_job', {'p_job_id': jobId});

  @override
  Future<ApiResult<void>> reopen(String jobId, int durationDays) => _mutate(
    'reopen_job',
    {'p_job_id': jobId, 'p_duration_days': durationDays},
  );

  Future<ApiResult<void>> _mutate(
    String rpc,
    Map<String, Object?> params,
  ) async {
    final id = params['p_job_id'];
    if (id is! String || !isUuid(id)) return _notFound();
    try {
      await _client.rpc<void>(rpc, params: params);
      return const ApiResult.success(null);
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Owner job action failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  static Map<String, Object?> _contentPayload(JobDraft value) => {
    'p_title': value.title,
    'p_description': value.description,
    'p_target_role': value.targetRole,
    'p_employment_type': value.employmentType,
    'p_area': value.area,
    'p_center_code': value.centerCode,
    'p_area_code': value.areaCode,
    'p_street_or_neighborhood': value.streetOrNeighborhood,
    'p_questions': [
      for (final question in value.questions)
        {'id': question.id, 'text': question.text},
    ],
    'p_salary_min_piasters': value.salaryMinPiasters,
    'p_salary_max_piasters': value.salaryMaxPiasters,
    'p_salary_period': value.salaryPeriod,
    'p_housing_provided': value.housingProvided,
    'p_transport_allowance': value.transportAllowance,
  };

  static Failure _failure(PostgrestException error) {
    final code = jobFailureCode(error.message);
    return VerificationFailure(message: code, code: code);
  }

  static ApiResult<T> _notFound<T>() => const ApiResult.failure(
    VerificationFailure(message: 'job_not_found', code: 'job_not_found'),
  );
  static ApiResult<T> _invalidFilter<T>() => const ApiResult.failure(
    VerificationFailure(message: 'invalid_filter', code: 'invalid_filter'),
  );
}
