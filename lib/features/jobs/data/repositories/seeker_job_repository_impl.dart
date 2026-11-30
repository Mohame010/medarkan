import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/jobs/data/models/seeker_job_model.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';
import 'package:medarkan/features/jobs/domain/repositories/seeker_job_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const seekerJobPageSize = 20;
const searchJobsRpcName = 'search_jobs';
const getJobDetailsRpcName = 'get_job_details';

String seekerJobFailureCode(String message) {
  const known = {
    'unauthorized',
    'invalid_filter',
    'invalid_location',
    'invalid_target_role',
    'invalid_employment_type',
    'unknown_reference',
    'job_not_found',
  };
  return known.contains(message) ? message : 'unknown';
}

Map<String, Object?> buildSearchJobsParameters({
  required JobSearchFilters filters,
  required double? latitude,
  required double? longitude,
  required SeekerJobCursor? after,
  required int limit,
}) => {
  'p_governorate_id': filters.governorateId,
  'p_target_role': filters.targetRole,
  'p_employment_type': filters.employmentType,
  'p_housing': filters.housing,
  'p_transport': filters.transport,
  'p_lat': latitude,
  'p_lng': longitude,
  'p_radius_km': filters.radiusKm,
  'p_limit': limit,
  'p_after_created_at': after?.createdAtRaw,
  'p_after_id': after?.id,
};

class SeekerJobRepositoryImpl implements SeekerJobRepository {
  SeekerJobRepositoryImpl({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  @override
  Future<ApiResult<SeekerJobPage>> search({
    required JobSearchFilters filters,
    required double? latitude,
    required double? longitude,
    SeekerJobCursor? after,
    int limit = seekerJobPageSize,
  }) async {
    if (after != null && !isUuid(after.id)) return _invalidFilter();
    try {
      final response = await _client.rpc<List<dynamic>>(
        searchJobsRpcName,
        params: buildSearchJobsParameters(
          filters: filters,
          latitude: latitude,
          longitude: longitude,
          after: after,
          limit: limit + 1,
        ),
      );
      final hasMore = response.length > limit;
      final rows = hasMore ? response.take(limit) : response;
      final items = rows
          .map((row) => SeekerJobModel.fromMap(row as Map<String, dynamic>))
          .toList(growable: false);
      final last = items.lastOrNull;
      return ApiResult.success(
        SeekerJobPage(
          items: items,
          nextCursor: hasMore && last != null
              ? SeekerJobCursor(createdAtRaw: last.createdAtRaw, id: last.id)
              : null,
        ),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error.message));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Seeker job search failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  @override
  Future<ApiResult<SeekerJob>> getDetails(String jobId) async {
    if (!isUuid(jobId)) return _notFound();
    try {
      final response = await _client.rpc<List<dynamic>>(
        getJobDetailsRpcName,
        params: {'p_job_id': jobId},
      );
      if (response.isEmpty) return _notFound();
      return ApiResult.success(
        SeekerJobModel.fromMap(response.first as Map<String, dynamic>),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    } on PostgrestException catch (error) {
      return ApiResult.failure(_failure(error.message));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Seeker job details failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'unknown'));
    }
  }

  static Failure _failure(String message) {
    final code = seekerJobFailureCode(message);
    return VerificationFailure(message: code, code: code);
  }

  static ApiResult<T> _notFound<T>() => const ApiResult.failure(
    VerificationFailure(message: 'job_not_found', code: 'job_not_found'),
  );

  static ApiResult<T> _invalidFilter<T>() => const ApiResult.failure(
    VerificationFailure(message: 'invalid_filter', code: 'invalid_filter'),
  );
}
