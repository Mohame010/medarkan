import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/job_draft.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';

abstract interface class JobRepository {
  Future<ApiResult<JobPage>> listMine({
    required JobListFilter filter,
    required DateTime now,
    String? pharmacyId,
    JobCursor? after,
    int limit = 20,
  });
  Future<ApiResult<Job?>> getById(String jobId);
  Future<ApiResult<String>> create(JobDraft draft, int durationDays);
  Future<ApiResult<void>> update(String jobId, JobDraft draft);
  Future<ApiResult<void>> close(String jobId);
  Future<ApiResult<void>> reopen(String jobId, int durationDays);
}
