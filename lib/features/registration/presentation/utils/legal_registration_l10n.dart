import 'package:medarkan/core/l10n/generated/app_localizations.dart';

String? legalRegistrationErrorMessage(AppLocalizations l10n, String code) =>
    switch (code) {
      'unauthorized' => l10n.legalErrorUnauthorized,
      'profile_missing' => l10n.legalErrorProfileMissing,
      'already_registered' => l10n.errorAlreadyRegistered,
      'invalid_name' => l10n.legalErrorInvalidName,
      'invalid_bar_number' => l10n.legalErrorInvalidBarNumber,
      'unknown_reference' => l10n.legalErrorUnknownReference,
      'invalid_bar_grade' => l10n.legalErrorInvalidGrade,
      'invalid_year' => l10n.validationYearInvalid,
      'invalid_specialties' => l10n.legalErrorInvalidSpecialties,
      'invalid_bio' => l10n.legalErrorInvalidBio,
      'contact_info_not_allowed' => l10n.legalErrorContactInfo,
      'invalid_rate' => l10n.legalErrorInvalidRate,
      'consent_required' => l10n.legalErrorConsentRequired,
      'wrong_role' => l10n.legalErrorWrongRole,
      _ => null,
    };
