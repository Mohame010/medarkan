import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';

abstract interface class SeekerJobRepository {
  Future<ApiResult<SeekerJobPage>> search({
    required JobSearchFilters filters,
    required double? latitude,
    required double? longitude,
    SeekerJobCursor? after,
    int limit = 20,
  });

  Future<ApiResult<SeekerJob>> getDetails(String jobId);
}
