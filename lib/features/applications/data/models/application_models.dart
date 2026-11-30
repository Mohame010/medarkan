import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

abstract final class ApplicationModels {
  static ApplicationEntitlements entitlement(Map<String, dynamic> map) =>
      ApplicationEntitlements(
        canApply: map['can_apply'] as bool? ?? false,
        credentialKind: map['credential_kind'] as String?,
        freeLimit: _integer(map['free_limit']),
        freeWindowDays: _integer(map['free_window_days']),
        freeUsed: _integer(map['free_used']),
        freeRemaining: _integer(map['free_remaining']),
        subscriptionRemaining: _integer(map['subscription_remaining']),
        freeResetsAt: _dateOrNull(map['free_resets_at']),
        subscriptionEndsAt: _dateOrNull(map['subscription_ends_at']),
        totalRemaining: _integer(map['total_remaining']),
      );

  static MyApplication mine(Map<String, dynamic> map) {
    final createdAtRaw = map['created_at'] as String;
    return MyApplication(
      id: map['application_id'] as String,
      jobId: map['job_id'] as String,
      status: map['status'] as String,
      jobTitle: map['job_title'] as String,
      pharmacyName: map['pharmacy_name'] as String,
      governorateNameAr: map['governorate_name_ar'] as String,
      governorateNameEn: map['governorate_name_en'] as String,
      createdAtRaw: createdAtRaw,
      createdAt: DateTime.parse(createdAtRaw),
      statusChangedAt: DateTime.parse(map['status_changed_at'] as String),
      isJobAvailable: map['is_job_available'] as bool? ?? false,
    );
  }

  static OwnerApplication owner(Map<String, dynamic> map) {
    final createdAtRaw = map['created_at'] as String;
    return OwnerApplication(
      id: map['application_id'] as String,
      jobId: map['job_id'] as String? ?? '',
      jobTitle: map['job_title'] as String? ?? '',
      status: map['status'] as String,
      createdAtRaw: createdAtRaw,
      createdAt: DateTime.parse(createdAtRaw),
      statusChangedAt: DateTime.parse(map['status_changed_at'] as String),
      applicantFullName: map['applicant_full_name'] as String,
      applicantKind: map['applicant_kind'] as String,
      governorateNameAr: map['governorate_name_ar'] as String,
      governorateNameEn: map['governorate_name_en'] as String,
      universityNameAr: map['university_name_ar'] as String?,
      universityNameEn: map['university_name_en'] as String?,
      graduationYear: (map['graduation_year'] as num?)?.toInt(),
      contactPhone: map['contact_phone'] as String,
      answers: _answers(map['answers']),
    );
  }

  static int _integer(Object? value) => (value as num?)?.toInt() ?? 0;
  static DateTime? _dateOrNull(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static List<JobQuestionAnswer> _answers(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map(
          (item) => JobQuestionAnswer(
            questionId: item['question_id']?.toString() ?? '',
            question: item['question']?.toString() ?? '',
            answer: item['answer']?.toString() ?? '',
          ),
        )
        .where((item) => item.question.isNotEmpty && item.answer.isNotEmpty)
        .toList(growable: false);
  }
}
