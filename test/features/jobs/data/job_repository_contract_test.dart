import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/jobs/data/models/job_model.dart';
import 'package:medarkan/features/jobs/data/repositories/job_repository_impl.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';

void main() {
  test('model preserves created_at microseconds as the raw cursor value', () {
    const raw = '2026-10-19T10:20:30.123456+00:00';
    final job = JobModel.fromMap(_row(raw, '00000000-0000-4000-8000-000000000002'));
    expect(job.createdAtRaw, raw);
    expect(
      buildOwnerJobCursorFilter(JobCursor(createdAtRaw: job.createdAtRaw, id: job.id)),
      'created_at.lt.$raw,and(created_at.eq.$raw,id.lt.${job.id})',
    );
  });

  test('equal timestamps use id as the strict second key without gaps', () {
    const raw = '2026-10-19T10:20:30.999999+00:00';
    const ids = [
      '00000000-0000-4000-8000-000000000003',
      '00000000-0000-4000-8000-000000000002',
      '00000000-0000-4000-8000-000000000001',
    ];
    final firstPage = ids.take(2).toList();
    final cursor = JobCursor(createdAtRaw: raw, id: firstPage.last);
    final secondPage = ids.where((id) => id.compareTo(cursor.id) < 0).toList();
    expect([...firstPage, ...secondPage], ids);
    expect({...firstPage, ...secondPage}.length, ids.length);
    expect(buildOwnerJobCursorFilter(cursor), contains('id.lt.${ids[1]}'));
  });

  test('maps every stable owner server error and hides unknown messages', () {
    const codes = {
      'unauthorized', 'profile_missing', 'wrong_role', 'pharmacy_not_found',
      'pharmacy_not_verified', 'pharmacy_location_required', 'invalid_title',
      'invalid_description', 'invalid_area', 'contact_info_not_allowed',
      'invalid_salary', 'invalid_target_role', 'invalid_employment_type',
      'invalid_duration', 'unknown_reference', 'too_many_open_jobs',
      'too_many_jobs_today', 'job_not_found', 'invalid_state', 'invalid_filter',
    };
    for (final code in codes) {
      expect(jobFailureCode(code), code);
    }
    expect(jobFailureCode('database details'), 'unknown');
  });
}

Map<String, dynamic> _row(String createdAt, String id) => {
  'id': id,
  'pharmacy_id': '00000000-0000-4000-8000-000000000001',
  'title': 'Community pharmacist',
  'description': 'A clear description with enough characters.',
  'target_role': 'pharmacist',
  'employment_type': 'full_time',
  'governorate_id': 1,
  'area': null,
  'salary_min_piasters': null,
  'salary_max_piasters': null,
  'salary_period': null,
  'housing_provided': false,
  'transport_allowance': false,
  'status': 'open',
  'expires_at': '2026-11-01T00:00:00.000000+00:00',
  'created_at': createdAt,
  'updated_at': '2026-10-19T10:20:30.123456+00:00',
  'pharmacies': {'name': 'Test', 'status': 'verified', 'location_set': true},
};
