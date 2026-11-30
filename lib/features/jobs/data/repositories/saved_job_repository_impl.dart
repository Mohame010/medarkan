import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/jobs/data/datasources/saved_jobs_local_data_source.dart';
import 'package:medarkan/features/jobs/data/models/saved_job_model.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/repositories/saved_job_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SavedJobRepositoryImpl implements SavedJobRepository {
  SavedJobRepositoryImpl({
    required SavedJobsLocalDataSource local,
    required SupabaseClient client,
  }) : _local = local,
       _client = client;

  final SavedJobsLocalDataSource _local;
  final SupabaseClient _client;

  @override
  Future<ApiResult<List<SeekerJob>>> getAll() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return _unauthorized();
    try {
      final rows = await _local.readForUser(userId);
      final jobs = rows.map(SavedJobModel.fromMap).toList(growable: false)
        ..sort((a, b) => b.createdAtRaw.compareTo(a.createdAtRaw));
      return ApiResult.success(jobs);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Loading saved jobs failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'saved_jobs_error'));
    }
  }

  @override
  Future<ApiResult<SeekerJob?>> get(String jobId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return _unauthorized();
    if (!isUuid(jobId)) return _invalidJob();
    try {
      final row = await _local.readOne(userId: userId, jobId: jobId);
      if (row == null) return const ApiResult.success(null);
      return ApiResult.success(SavedJobModel.fromMap(row));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Loading saved job locally failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'saved_jobs_error'));
    }
  }

  @override
  Future<ApiResult<void>> save(SeekerJob job) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return _unauthorized();
    if (!isUuid(job.id)) return _invalidJob();
    try {
      await _local.put(
        userId: userId,
        jobId: job.id,
        value: SavedJobModel.toMap(job),
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Saving job locally failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'saved_jobs_error'));
    }
  }

  @override
  Future<ApiResult<void>> remove(String jobId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return _unauthorized();
    if (!isUuid(jobId)) return _invalidJob();
    try {
      await _local.delete(userId: userId, jobId: jobId);
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Removing saved job failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ApiResult.failure(UnknownFailure(code: 'saved_jobs_error'));
    }
  }

  static ApiResult<T> _unauthorized<T>() => const ApiResult.failure(
    VerificationFailure(message: 'unauthorized', code: 'unauthorized'),
  );

  static ApiResult<T> _invalidJob<T>() => const ApiResult.failure(
    VerificationFailure(message: 'job_not_found', code: 'job_not_found'),
  );
}
