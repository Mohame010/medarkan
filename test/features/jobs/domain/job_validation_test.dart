import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';

import '../job_fixtures.dart';

void main() {
  group('JobValidation contact deterrence', () {
    for (final value in [
      '01012345678',
      '٠١٠١٢٣٤٥٦٧٨',
      '+20 10-1234-5678',
      '010.1234.5678',
      'www.example.test',
      'https://example.test',
      't.me/name',
      'wa.me/201012345678',
      'name@example',
      'example.com',
    ]) {
      test('rejects $value', () {
        expect(JobValidation.containsContactInfo(value), isTrue);
      });
    }

    for (final value in [
      'Salary 5000-7000 EGP',
      'Working hours from 9 to 5',
      'Requires 3 years experience',
    ]) {
      test('accepts non-contact example: $value', () {
        expect(JobValidation.containsContactInfo(value), isFalse);
      });
    }
  });

  test('area is optional and validates non-empty length', () {
    expect(JobValidation.validateArea(''), isNull);
    expect(JobValidation.validateArea('A'), JobFieldError.area);
    expect(JobValidation.validateArea('Nasr City'), isNull);
  });

  test('job description is optional but validates content when provided', () {
    expect(JobValidation.validateDescription(''), isNull);
    expect(
      JobValidation.validateDescription('short'),
      JobFieldError.description,
    );
    expect(JobValidation.validateDescription('a' * 19), JobFieldError.description);
    expect(JobValidation.validateDescription('a' * 20), isNull);
    expect(
      JobValidation.validateDescription(
        'Clear responsibilities and working hours for the selected shift.',
      ),
      isNull,
    );
    expect(
      JobValidation.validateDescription(
        'خبرة 3 سنوات مع إجادة التعامل مع العملاء والعمل الجماعي',
      ),
      isNull,
    );
    expect(
      JobValidation.validateDescription(
        'للتواصل على رقم 1234 لمعرفة تفاصيل الوظيفة ومواعيد العمل',
      ),
      JobFieldError.description,
    );
    expect(
      JobValidation.validateDescription(
        'للتواصل على رقم ١٢٣٤ لمعرفة تفاصيل الوظيفة ومواعيد العمل',
      ),
      JobFieldError.description,
    );
  });

  test('converts Arabic and ASCII EGP integers to piasters and back', () {
    expect(JobValidation.egpToPiasters('٥٠٠٠'), 500000);
    expect(JobValidation.egpToPiasters('7000'), 700000);
    expect(JobValidation.piastersToEgp(500000), '5000');
  });

  test('maximum field lengths stay aligned with validation rules', () {
    expect(JobValidation.validateTitle('a' * 100), isNull);
    expect(JobValidation.validateTitle('a' * 101), JobFieldError.title);
    expect(JobValidation.validateDescription('a' * 2000), isNull);
    expect(
      JobValidation.validateDescription('a' * 2001),
      JobFieldError.description,
    );
    expect(JobValidation.validateArea('a' * 80), isNull);
    expect(JobValidation.validateArea('a' * 81), JobFieldError.area);
  });

  test('allows either salary bound but requires a period', () {
    expect(
      JobValidation.validateSalary(
        minimumPiasters: 500000,
        maximumPiasters: null,
        period: 'month',
      ),
      isNull,
    );
    expect(
      JobValidation.validateSalary(
        minimumPiasters: null,
        maximumPiasters: 700000,
        period: 'shift',
      ),
      isNull,
    );
    expect(
      JobValidation.validateSalary(
        minimumPiasters: 500000,
        maximumPiasters: null,
        period: null,
      ),
      JobFieldError.salaryPeriod,
    );
  });

  test(
    'closed and device-clock-expired jobs can reopen but valid open jobs cannot',
    () {
      final now = DateTime.utc(2026, 10, 19);
      expect(jobFixture(status: 'closed').canReopen(now), isTrue);
      expect(
        jobFixture(expiresAt: DateTime.utc(2026, 10, 18)).canReopen(now),
        isTrue,
      );
      expect(
        jobFixture(expiresAt: DateTime.utc(2026, 10, 20)).canReopen(now),
        isFalse,
      );
    },
  );
}
