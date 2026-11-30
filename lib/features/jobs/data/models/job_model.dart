import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

abstract final class JobModel {
  static Job fromMap(Map<String, dynamic> map) {
    final pharmacy = map['pharmacies'] as Map<String, dynamic>? ?? const {};
    return Job(
      id: map['id'] as String,
      pharmacyId: map['pharmacy_id'] as String,
      pharmacyName: pharmacy['name'] as String? ?? '',
      pharmacyVerified: pharmacy['status'] == 'verified',
      pharmacyLocationSet: pharmacy['location_set'] as bool? ?? false,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      targetRole: map['target_role'] as String,
      employmentType: map['employment_type'] as String,
      governorateId: map['governorate_id'] as int,
      area: map['area'] as String?,
      centerCode: map['center_code'] as String?,
      areaCode: map['area_code'] as String?,
      streetOrNeighborhood: map['street_or_neighborhood'] as String?,
      questions: _questions(map['questions']),
      salaryMinPiasters: map['salary_min_piasters'] as int?,
      salaryMaxPiasters: map['salary_max_piasters'] as int?,
      salaryPeriod: map['salary_period'] as String?,
      housingProvided: map['housing_provided'] as bool,
      transportAllowance: map['transport_allowance'] as bool,
      status: map['status'] as String,
      expiresAt: DateTime.parse(map['expires_at'] as String),
      createdAtRaw: map['created_at'] as String,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  static List<JobQuestion> _questions(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map(
          (item) => JobQuestion(
            id: item['id']?.toString() ?? '',
            text: item['text']?.toString() ?? '',
          ),
        )
        .where((item) => item.id.isNotEmpty && item.text.isNotEmpty)
        .toList(growable: false);
  }
}
