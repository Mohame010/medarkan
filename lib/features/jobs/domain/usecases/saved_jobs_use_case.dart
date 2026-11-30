import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/repositories/saved_job_repository.dart';

class SavedJobsUseCase {
  const SavedJobsUseCase(this._repository);

  final SavedJobRepository _repository;

  Future<ApiResult<List<SeekerJob>>> getAll() => _repository.getAll();

  Future<ApiResult<SeekerJob?>> get(String jobId) => _repository.get(jobId);

  Future<ApiResult<void>> save(SeekerJob job) => _repository.save(job);

  Future<ApiResult<void>> remove(String jobId) => _repository.remove(jobId);
}
