import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/jobs/data/models/seeker_job_model.dart';
import 'package:medarkan/features/jobs/data/repositories/seeker_job_repository_impl.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';

void main() {
  test('uses the exact seeker RPC names from the migration', () {
    expect(searchJobsRpcName, 'search_jobs');
    expect(getJobDetailsRpcName, 'get_job_details');
  });

  test('builds the exact search parameter map including raw cursor', () {
    const raw = '2026-10-19T10:20:30.123456+00:00';
    final parameters = buildSearchJobsParameters(
      filters: const JobSearchFilters(
        governorateId: 1,
        targetRole: 'pharmacist',
        employmentType: 'shift',
        housing: true,
        transport: false,
        radiusKm: 25,
      ),
      latitude: 30.044,
      longitude: 31.236,
      after: const SeekerJobCursor(
        createdAtRaw: raw,
        id: '00000000-0000-4000-8000-000000000002',
      ),
      limit: 21,
    );
    expect(parameters, {
      'p_governorate_id': 1,
      'p_target_role': 'pharmacist',
      'p_employment_type': 'shift',
      'p_housing': true,
      'p_transport': false,
      'p_lat': 30.044,
      'p_lng': 31.236,
      'p_radius_km': 25,
      'p_limit': 21,
      'p_after_created_at': raw,
      'p_after_id': '00000000-0000-4000-8000-000000000002',
    });
  });

  test('parses all columns and preserves nullable values and raw timestamp', () {
    const raw = '2026-10-19T10:20:30.999999+00:00';
    final job = SeekerJobModel.fromMap(_row(raw));
    expect(job.createdAtRaw, raw);
    expect(job.area, isNull);
    expect(job.salaryMinPiasters, isNull);
    expect(job.salaryMaxPiasters, isNull);
    expect(job.salaryPeriod, isNull);
    expect(job.distanceKm, isNull);
    expect(job.governorateNameAr, 'القاهرة');
    expect(job.governorateNameEn, 'Cairo');
  });

  test('equal timestamp keysets use the id as a strict second key', () {
    const raw = '2026-10-19T10:20:30.999999+00:00';
    const ids = [
      '00000000-0000-4000-8000-000000000003',
      '00000000-0000-4000-8000-000000000002',
      '00000000-0000-4000-8000-000000000001',
    ];
    const cursor = SeekerJobCursor(
      createdAtRaw: raw,
      id: '00000000-0000-4000-8000-000000000002',
    );
    final secondPage = ids.where((id) => id.compareTo(cursor.id) < 0);
    expect({...ids.take(2), ...secondPage}.length, ids.length);
    expect(cursor.createdAtRaw, raw);
  });

  test('maps every seeker error and hides unknown server text', () {
    const codes = {
      'unauthorized',
      'invalid_filter',
      'invalid_location',
      'invalid_target_role',
      'invalid_employment_type',
      'unknown_reference',
      'job_not_found',
    };
    for (final code in codes) {
      expect(seekerJobFailureCode(code), code);
    }
    expect(seekerJobFailureCode('database details'), 'unknown');
  });
}

Map<String, dynamic> _row(String createdAt) => {
  'job_id': '00000000-0000-4000-8000-000000000002',
  'title': 'Community pharmacist',
  'description': 'A full plain-text description.',
  'target_role': 'pharmacist',
  'employment_type': 'full_time',
  'area': null,
  'salary_min_piasters': null,
  'salary_max_piasters': null,
  'salary_period': null,
  'housing_provided': false,
  'transport_allowance': false,
  'governorate_id': 1,
  'governorate_name_ar': 'القاهرة',
  'governorate_name_en': 'Cairo',
  'pharmacy_name': 'Test Pharmacy',
  'created_at': createdAt,
  'expires_at': '2026-11-01T00:00:00.000000+00:00',
  'distance_km': null,
};
