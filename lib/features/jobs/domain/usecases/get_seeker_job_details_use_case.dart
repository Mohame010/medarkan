import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/repositories/seeker_job_repository.dart';

class GetSeekerJobDetailsUseCase {
  const GetSeekerJobDetailsUseCase(this._repository);

  final SeekerJobRepository _repository;

  Future<ApiResult<SeekerJob>> call(String jobId) =>
      _repository.getDetails(jobId);
}
