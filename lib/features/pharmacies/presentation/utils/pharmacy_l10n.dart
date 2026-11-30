import 'package:medarkan/core/l10n/generated/app_localizations.dart';

String pharmacyErrorMessage(AppLocalizations l10n, String? code) =>
    switch (code) {
      'unauthorized' => l10n.pharmacyErrorUnauthorized,
      'profile_missing' => l10n.pharmacyErrorProfileMissing,
      'wrong_role' => l10n.pharmacyErrorWrongRole,
      'pharmacy_not_found' => l10n.pharmacyErrorNotFound,
      'pharmacy_locked' => l10n.pharmacyErrorLocked,
      'too_many_pharmacies' => l10n.pharmacyErrorTooMany,
      'duplicate_pharmacy' => l10n.pharmacyErrorDuplicate,
      'consent_required' => l10n.pharmacyErrorConsent,
      'invalid_applicant_relation' => l10n.pharmacyErrorRelation,
      'invalid_id_type' => l10n.pharmacyErrorIdType,
      'invalid_name' => l10n.pharmacyErrorName,
      'invalid_license' => l10n.pharmacyErrorLicense,
      'invalid_address' => l10n.pharmacyErrorAddress,
      'unknown_reference' => l10n.pharmacyErrorReference,
      'request_pending' => l10n.pharmacyErrorPending,
      'already_verified' => l10n.pharmacyErrorVerified,
      'request_not_found' => l10n.pharmacyErrorRequestNotFound,
      'invalid_state' => l10n.pharmacyErrorInvalidState,
      'challenge_expired' => l10n.pharmacyErrorExpired,
      'missing_files' => l10n.pharmacyErrorMissingFiles,
      'too_many_attempts' => l10n.pharmacyTooManyAttempts,
      'offline' => l10n.pharmacyErrorOffline,
      _ => l10n.pharmacyErrorUnknown,
    };

String pharmacyReasonMessage(AppLocalizations l10n, String? code) =>
    switch (code) {
      'applicant_mismatch' => l10n.pharmacyReasonApplicantMismatch,
      'license_mismatch' => l10n.pharmacyReasonLicenseMismatch,
      'facade_mismatch' => l10n.pharmacyReasonFacadeMismatch,
      'code_invalid' => l10n.pharmacyReasonCodeInvalid,
      'document_unreadable' => l10n.pharmacyReasonDocumentUnreadable,
      'document_suspicious' => l10n.pharmacyReasonDocumentSuspicious,
      'authorization_missing' => l10n.pharmacyReasonAuthorizationMissing,
      'other' => l10n.pharmacyReasonOther,
      _ => l10n.pharmacyReasonFallback,
    };
