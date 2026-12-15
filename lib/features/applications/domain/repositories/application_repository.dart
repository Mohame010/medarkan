import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

abstract class ApplicationRepository {
  Future<ApiResult<ApplicationEntitlements>> getEntitlements();

  Future<ApiResult<String>> apply({
    required String jobId,
    required bool consentShare,
    String? contactPhone,
    String? cvUrl,
    List<JobQuestionAnswer> answers = const [],
  });

  Future<ApiResult<void>> withdraw(String applicationId);
  Future<ApiResult<String?>> getOwnerCv(String applicationId);

  Future<ApiResult<MyApplicationPage>> listMine({
    String? status,
    ApplicationCursor? after,
  });

  Future<ApiResult<Map<String, MyApplication>>> getMineForJobs(
    List<String> jobIds,
  );

  Future<ApiResult<OwnerApplicationPage>> listForJob({
    required String jobId,
    String? status,
    ApplicationCursor? after,
  });

  Future<ApiResult<OwnerApplicationPage>> listForOwner({
    OwnerApplicationsSort sort = OwnerApplicationsSort.newest,
    ApplicationCursor? after,
  });

  Future<ApiResult<void>> setOwnerStatus({
    required String applicationId,
    required String status,
  });
}
