import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/applications/data/models/application_models.dart';
import 'package:medarkan/features/applications/data/repositories/application_repository_contract.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';

void main() {
  test('uses the exact application RPC names', () {
    expect(getMyEntitlementsRpcName, 'get_my_entitlements');
    expect(applyToJobRpcName, 'apply_to_job');
    expect(withdrawApplicationRpcName, 'withdraw_application');
    expect(myApplicationsRpcName, 'my_applications');
    expect(myApplicationsForJobsRpcName, 'my_applications_for_jobs');
    expect(ownerListApplicationsRpcName, 'owner_list_applications');
    expect(ownerSetApplicationStatusRpcName, 'owner_set_application_status');
  });

  test('builds newest-first cursor parameters with one look-ahead row', () {
    const cursor = ApplicationCursor(
      createdAtRaw: '2026-10-19T10:20:30.123456+00:00',
      id: '00000000-0000-4000-8000-000000000003',
    );
    expect(
      buildMyApplicationsParameters(
        status: ApplicationStatuses.submitted,
        after: cursor,
      ),
      {
        'p_status': 'submitted',
        'p_limit': 21,
        'p_after_created_at': cursor.createdAtRaw,
        'p_after_id': cursor.id,
      },
    );
    expect(
      buildOwnerApplicationsParameters(
        jobId: '00000000-0000-4000-8000-000000000002',
        status: null,
        after: cursor,
      ),
      {
        'p_job_id': '00000000-0000-4000-8000-000000000002',
        'p_status': null,
        'p_limit': 21,
        'p_after_created_at': cursor.createdAtRaw,
        'p_after_id': cursor.id,
      },
    );
  });

  test('parses entitlement and application result columns', () {
    final entitlement = ApplicationModels.entitlement({
      'can_apply': true,
      'credential_kind': 'pharmacist',
      'free_limit': 3,
      'free_window_days': 30,
      'free_used': 1,
      'free_remaining': 2,
      'subscription_remaining': 4,
      'free_resets_at': '2026-11-01T00:00:00+00:00',
      'subscription_ends_at': null,
      'total_remaining': 6,
    });
    final mine = ApplicationModels.mine(_myRow);
    final owner = ApplicationModels.owner(_ownerRow);

    expect(entitlement.totalRemaining, 6);
    expect(entitlement.subscriptionEndsAt, isNull);
    expect(mine.canWithdraw, isTrue);
    expect(mine.createdAtRaw, _createdAt);
    expect(owner.universityNameEn, isNull);
    expect(owner.allowedNextStatuses, contains(ApplicationStatuses.hired));
  });

  test('allows known codes and hides unknown server text', () {
    for (final code in [
      'unauthorized',
      'profile_missing',
      'not_verified',
      'credential_expired',
      'role_mismatch',
      'job_not_found',
      'cannot_apply_own',
      'already_applied',
      'too_many_applications_today',
      'quota_exhausted',
      'consent_required',
      'contact_phone_required',
      'invalid_phone',
      'application_not_found',
      'invalid_state',
      'invalid_status',
      'invalid_filter',
    ]) {
      expect(applicationFailureCode(code), code);
    }
    expect(applicationFailureCode('database internals'), 'unknown');
  });
}

const _createdAt = '2026-10-19T10:20:30.123456+00:00';
const _myRow = <String, dynamic>{
  'application_id': '00000000-0000-4000-8000-000000000003',
  'job_id': '00000000-0000-4000-8000-000000000002',
  'status': 'submitted',
  'job_title': 'Pharmacist',
  'pharmacy_name': 'Test Pharmacy',
  'governorate_name_ar': 'القاهرة',
  'governorate_name_en': 'Cairo',
  'created_at': _createdAt,
  'status_changed_at': _createdAt,
  'is_job_available': true,
};
const _ownerRow = <String, dynamic>{
  'application_id': '00000000-0000-4000-8000-000000000003',
  'status': 'submitted',
  'created_at': _createdAt,
  'status_changed_at': _createdAt,
  'applicant_full_name': 'Test Applicant',
  'applicant_kind': 'pharmacist',
  'governorate_name_ar': 'القاهرة',
  'governorate_name_en': 'Cairo',
  'university_name_ar': null,
  'university_name_en': null,
  'graduation_year': 2025,
  'contact_phone': '+201000000000',
};
