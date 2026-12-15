import 'package:medarkan/features/applications/domain/entities/application_entities.dart';

const applicationPageSize = 20;
const getMyEntitlementsRpcName = 'get_my_entitlements';
const applyToJobRpcName = 'apply_to_job_with_cv';
const withdrawApplicationRpcName = 'withdraw_application';
const myApplicationsRpcName = 'my_applications';
const myApplicationsForJobsRpcName = 'my_applications_for_jobs';
const ownerListApplicationsRpcName = 'owner_list_applications';
const ownerListAllApplicationsRpcName = 'owner_list_all_applications';
const ownerSetApplicationStatusRpcName = 'owner_set_application_status';

String applicationFailureCode(String message) {
  const known = {
    'unauthorized',
    'profile_missing',
    'invalid_filter',
    'invalid_status',
    'invalid_state',
    'job_not_found',
    'job_unavailable',
    'application_not_found',
    'already_applied',
    'not_verified',
    'credential_expired',
    'ineligible_role',
    'role_mismatch',
    'cannot_apply_own',
    'too_many_applications_today',
    'quota_exhausted',
    'consent_required',
    'contact_phone_required',
    'invalid_phone',
    'forbidden',
    'answers_required',
    'invalid_cv_url',
  };
  return known.contains(message) ? message : 'unknown';
}

Map<String, Object?> buildMyApplicationsParameters({
  required String? status,
  required ApplicationCursor? after,
  int limit = applicationPageSize,
}) => {
  'p_status': status,
  'p_limit': limit + 1,
  'p_after_created_at': after?.createdAtRaw,
  'p_after_id': after?.id,
};

Map<String, Object?> buildOwnerApplicationsParameters({
  required String jobId,
  required String? status,
  required ApplicationCursor? after,
  int limit = applicationPageSize,
}) => {
  'p_job_id': jobId,
  'p_status': status,
  'p_limit': limit + 1,
  'p_after_created_at': after?.createdAtRaw,
  'p_after_id': after?.id,
};
