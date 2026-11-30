import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

abstract final class SavedJobModel {
  static Map<String, Object?> toMap(SeekerJob job) => {
    'id': job.id,
    'title': job.title,
    'description': job.description,
    'target_role': job.targetRole,
    'employment_type': job.employmentType,
    'area': job.area,
    'center_code': job.centerCode,
    'area_code': job.areaCode,
    'street_or_neighborhood': job.streetOrNeighborhood,
    'questions': [
      for (final question in job.questions)
        {'id': question.id, 'text': question.text},
    ],
    'salary_min_piasters': job.salaryMinPiasters,
    'salary_max_piasters': job.salaryMaxPiasters,
    'salary_period': job.salaryPeriod,
    'housing_provided': job.housingProvided,
    'transport_allowance': job.transportAllowance,
    'governorate_id': job.governorateId,
    'governorate_name_ar': job.governorateNameAr,
    'governorate_name_en': job.governorateNameEn,
    'pharmacy_name': job.pharmacyName,
    'created_at': job.createdAtRaw,
    'expires_at': job.expiresAt.toUtc().toIso8601String(),
    'saved_at': DateTime.now().toUtc().toIso8601String(),
  };

  static SeekerJob fromMap(Map<dynamic, dynamic> map) => SeekerJob(
    id: map['id'] as String,
    title: map['title'] as String,
    description: map['description'] as String?,
    targetRole: map['target_role'] as String,
    employmentType: map['employment_type'] as String,
    area: map['area'] as String?,
    centerCode: map['center_code'] as String?,
    areaCode: map['area_code'] as String?,
    streetOrNeighborhood: map['street_or_neighborhood'] as String?,
    questions: _questions(map['questions']),
    salaryMinPiasters: (map['salary_min_piasters'] as num?)?.toInt(),
    salaryMaxPiasters: (map['salary_max_piasters'] as num?)?.toInt(),
    salaryPeriod: map['salary_period'] as String?,
    housingProvided: map['housing_provided'] as bool,
    transportAllowance: map['transport_allowance'] as bool,
    governorateId: (map['governorate_id'] as num).toInt(),
    governorateNameAr: map['governorate_name_ar'] as String,
    governorateNameEn: map['governorate_name_en'] as String,
    pharmacyName: map['pharmacy_name'] as String,
    createdAtRaw: map['created_at'] as String,
    expiresAt: DateTime.parse(map['expires_at'] as String),
    distanceKm: null,
  );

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
