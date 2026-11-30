import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/job_draft.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/jobs/domain/repositories/job_repository.dart';

class OwnerJobsUseCase {
  const OwnerJobsUseCase(this._repository);
  final JobRepository _repository;

  Future<ApiResult<JobPage>> list({
    required JobListFilter filter,
    required DateTime now,
    String? pharmacyId,
    JobCursor? after,
  }) => _repository.listMine(
    filter: filter,
    now: now,
    pharmacyId: pharmacyId,
    after: after,
  );

  Future<ApiResult<Job?>> get(String id) => _repository.getById(id);
  Future<ApiResult<String>> create(JobDraft draft, int durationDays) =>
      _repository.create(draft, durationDays);
  Future<ApiResult<void>> update(String id, JobDraft draft) =>
      _repository.update(id, draft);
  Future<ApiResult<void>> close(String id) => _repository.close(id);
  Future<ApiResult<void>> reopen(String id, int durationDays) =>
      _repository.reopen(id, durationDays);
}
