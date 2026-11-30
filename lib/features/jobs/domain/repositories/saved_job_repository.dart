import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';

abstract interface class SavedJobRepository {
  Future<ApiResult<List<SeekerJob>>> getAll();

  Future<ApiResult<SeekerJob?>> get(String jobId);

  Future<ApiResult<void>> save(SeekerJob job);

  Future<ApiResult<void>> remove(String jobId);
}
