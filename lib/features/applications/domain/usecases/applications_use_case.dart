import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/repositories/application_repository.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

class ApplicationsUseCase {
  const ApplicationsUseCase(this._repository);
  final ApplicationRepository _repository;

  Future<ApiResult<ApplicationEntitlements>> entitlements() =>
      _repository.getEntitlements();

  Future<ApiResult<String>> apply({
    required String jobId,
    required bool consentShare,
    String? contactPhone,
    List<JobQuestionAnswer> answers = const [],
  }) => _repository.apply(
    jobId: jobId,
    consentShare: consentShare,
    contactPhone: contactPhone,
    answers: answers,
  );

  Future<ApiResult<void>> withdraw(String applicationId) =>
      _repository.withdraw(applicationId);

  Future<ApiResult<MyApplicationPage>> listMine({
    String? status,
    ApplicationCursor? after,
  }) => _repository.listMine(status: status, after: after);

  Future<ApiResult<Map<String, MyApplication>>> mineForJobs(
    List<String> jobIds,
  ) => _repository.getMineForJobs(jobIds);

  Future<ApiResult<OwnerApplicationPage>> listForJob({
    required String jobId,
    String? status,
    ApplicationCursor? after,
  }) => _repository.listForJob(jobId: jobId, status: status, after: after);

  Future<ApiResult<OwnerApplicationPage>> listForOwner({
    OwnerApplicationsSort sort = OwnerApplicationsSort.newest,
    ApplicationCursor? after,
  }) => _repository.listForOwner(sort: sort, after: after);

  Future<ApiResult<void>> setOwnerStatus({
    required String applicationId,
    required String status,
  }) =>
      _repository.setOwnerStatus(applicationId: applicationId, status: status);
}
