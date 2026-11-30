import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';

String applicationStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      ApplicationStatuses.submitted => l10n.applicationsStatusSubmitted,
      ApplicationStatuses.shortlisted => l10n.applicationsStatusShortlisted,
      ApplicationStatuses.rejected => l10n.applicationsStatusRejected,
      ApplicationStatuses.hired => l10n.applicationsStatusHired,
      ApplicationStatuses.withdrawn => l10n.applicationsStatusWithdrawn,
      _ => l10n.applicationsErrorGeneric,
    };

String applicationStatusActionLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      ApplicationStatuses.shortlisted => l10n.applicationsSetShortlisted,
      ApplicationStatuses.rejected => l10n.applicationsSetRejected,
      ApplicationStatuses.hired => l10n.applicationsSetHired,
      _ => applicationStatusLabel(l10n, status),
    };

String applicantKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'pharmacist' => l10n.jobRolePharmacist,
  'intern' => l10n.jobRoleIntern,
  _ => kind,
};

String applicationErrorMessage(
  AppLocalizations l10n,
  String? code,
) => switch (code) {
  'offline' => l10n.jobErrorOffline,
  'already_applied' => l10n.applicationsErrorAlreadyApplied,
  'not_verified' => l10n.applicationsErrorNotVerified,
  'credential_expired' => l10n.applicationsErrorCredentialExpired,
  'ineligible_role' || 'role_mismatch' => l10n.applicationsErrorIneligibleRole,
  'cannot_apply_own' => l10n.applicationsErrorOwnJob,
  'too_many_applications_today' => l10n.applicationsErrorDailyLimit,
  'quota_exhausted' => l10n.applicationsErrorQuotaExhausted,
  'consent_required' => l10n.applicationsErrorConsentRequired,
  'contact_phone_required' => l10n.applicationsErrorPhoneRequired,
  'invalid_phone' => l10n.applicationsErrorInvalidPhone,
  'answers_required' => l10n.applicationsAnswersRequired,
  'job_unavailable' || 'job_not_found' => l10n.applicationsErrorJobUnavailable,
  'application_not_found' => l10n.applicationsErrorNotFound,
  'profile_missing' => l10n.applicationsErrorProfileMissing,
  'invalid_state' => l10n.applicationsErrorInvalidState,
  'forbidden' => l10n.applicationsErrorForbidden,
  _ => l10n.applicationsErrorGeneric,
};
