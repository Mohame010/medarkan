import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';

String jobErrorMessage(AppLocalizations l10n, String? code) => switch (code) {
  'unauthorized' => l10n.jobErrorUnauthorized,
  'profile_missing' => l10n.jobErrorProfileMissing,
  'wrong_role' => l10n.jobErrorWrongRole,
  'pharmacy_not_found' => l10n.jobErrorPharmacyNotFound,
  'pharmacy_not_verified' => l10n.jobErrorPharmacyNotVerified,
  'pharmacy_location_required' => l10n.jobErrorLocationRequired,
  'invalid_title' => l10n.jobErrorTitle,
  'invalid_description' => l10n.jobErrorDescription,
  'invalid_area' => l10n.jobErrorArea,
  'invalid_location_details' => l10n.jobErrorLocationDetails,
  'invalid_questions' => l10n.jobQuestionsHelper,
  'contact_info_not_allowed' => l10n.jobErrorContact,
  'invalid_salary' => l10n.jobErrorSalary,
  'invalid_target_role' => l10n.jobErrorTargetRole,
  'invalid_employment_type' => l10n.jobErrorEmploymentType,
  'invalid_duration' => l10n.jobErrorDuration,
  'unknown_reference' => l10n.jobErrorReference,
  'too_many_open_jobs' => l10n.jobErrorOpenLimit,
  'too_many_jobs_today' => l10n.jobErrorDailyLimit,
  'job_not_found' => l10n.jobErrorNotFound,
  'invalid_state' => l10n.jobErrorInvalidState,
  'invalid_filter' => l10n.jobErrorInvalidFilter,
  'invalid_location' => l10n.seekerJobErrorInvalidLocation,
  'location_required' => l10n.seekerJobErrorLocationRequired,
  'offline' => l10n.jobErrorOffline,
  _ => l10n.jobErrorUnknown,
};

String jobStatusLabel(AppLocalizations l10n, JobDisplayStatus status) =>
    switch (status) {
      JobDisplayStatus.open => l10n.jobsStatusOpen,
      JobDisplayStatus.closed => l10n.jobsStatusClosed,
      JobDisplayStatus.expired => l10n.jobsStatusExpired,
    };

String jobTargetRoleLabel(AppLocalizations l10n, String code) => switch (code) {
  'pharmacist' => l10n.jobRolePharmacist,
  'intern' => l10n.jobRoleIntern,
  _ => l10n.jobRoleBoth,
};

String jobEmploymentLabel(AppLocalizations l10n, String code) => switch (code) {
  'full_time' => l10n.jobEmploymentFullTime,
  'part_time' => l10n.jobEmploymentPartTime,
  _ => l10n.jobEmploymentShift,
};

String seekerJobSalary(AppLocalizations l10n, SeekerJob job, String locale) {
  final minimum = job.salaryMinPiasters;
  final maximum = job.salaryMaxPiasters;
  if (minimum == null && maximum == null) return l10n.seekerSalaryNotSpecified;
  final period = job.salaryPeriod == 'shift'
      ? l10n.jobSalaryShift
      : l10n.jobSalaryMonth;
  String format(int piasters) {
    final decimalDigits = piasters % 100 == 0 ? 0 : 2;
    return NumberFormat.currency(
      locale: locale,
      symbol: '',
      decimalDigits: decimalDigits,
    ).format(piasters / 100).trim();
  }

  if (minimum != null && maximum != null && minimum == maximum) {
    return l10n.seekerSalaryExact(format(minimum), period);
  }
  if (minimum != null && maximum != null) {
    return l10n.seekerSalaryRange(format(minimum), format(maximum), period);
  }
  if (minimum != null) return l10n.seekerSalaryFrom(format(minimum), period);
  return l10n.seekerSalaryUpTo(format(maximum!), period);
}

String seekerJobRelativeTime(
  AppLocalizations l10n,
  DateTime? createdAt,
  DateTime now,
) {
  if (createdAt == null) return l10n.seekerJobsPostedNow;
  final difference = now.difference(createdAt.toLocal());
  if (difference.inMinutes < 1) return l10n.seekerJobsPostedNow;
  if (difference.inHours < 1) {
    return l10n.seekerJobsPostedMinutes(difference.inMinutes);
  }
  if (difference.inDays < 1) {
    return l10n.seekerJobsPostedHours(difference.inHours);
  }
  if (difference.inDays < 7) {
    return l10n.seekerJobsPostedDays(difference.inDays);
  }
  return l10n.seekerJobsPostedWeeks(difference.inDays ~/ 7);
}
