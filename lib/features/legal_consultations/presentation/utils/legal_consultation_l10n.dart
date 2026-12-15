import 'package:medarkan/core/l10n/generated/app_localizations.dart';

String legalConsultationError(
  AppLocalizations l10n,
  String? code,
) => switch (code) {
  'unauthorized' => l10n.legalErrorUnauthorized,
  'forbidden' => l10n.legalServiceForbidden,
  'profile_missing' => l10n.legalErrorProfileMissing,
  'wrong_role' => l10n.legalErrorWrongRole,
  'not_verified' => l10n.legalServiceNotVerified,
  'pharmacy_required' || 'no_verified_pharmacy' => l10n.legalOwnerSelectPharmacy,
  'credential_expired' => l10n.legalServiceCredentialExpired,
  'consultant_suspended' => l10n.legalServiceSuspended,
  'unknown_reference' || 'invalid_filter' => l10n.legalErrorUnknownReference,
  'request_not_found' => l10n.legalServiceRequestNotFound,
  'request_not_open' => l10n.legalServiceRequestNotOpen,
  'request_expired' => l10n.legalServiceRequestExpired,
  'invalid_state' => l10n.legalServiceInvalidState,
  'invalid_proposal' => l10n.legalServiceInvalidProposal,
  'already_proposed' => l10n.legalServiceAlreadyProposed,
  'cannot_propose_own' => l10n.legalServiceCannotProposeOwn,
  'proposal_limit_reached' ||
  'too_many_requests_today' ||
  'too_many_open_requests' ||
  'too_many_direct_inquiries' ||
  'quota_exhausted' => l10n.legalServiceQuotaExhausted,
  'consent_required' => l10n.legalErrorConsentRequired,
  'proposal_not_found' => l10n.legalServiceProposalNotFound,
  'contact_info_not_allowed' => l10n.legalErrorContactInfo,
  'invalid_specialties' => l10n.legalErrorInvalidSpecialties,
  'invalid_bio' => l10n.legalErrorInvalidBio,
  'invalid_rate' => l10n.legalErrorInvalidRate,
  'contact_phone_required' || 'invalid_phone' => l10n.validationPhoneInvalid,
  'already_reviewed' => l10n.legalErrorAlreadyReviewed,
  'review_not_allowed' => l10n.legalErrorReviewNotAllowed,
  _ => l10n.unexpectedError,
};

String legalSpecialtyName(AppLocalizations l10n, String code) => switch (code) {
  'pharmacy_licensing_regulation' => l10n.legalSpecialtyPharmacyLicensing,
  'inspections_administrative_reports' => l10n.legalSpecialtyInspections,
  'lease_property' => l10n.legalSpecialtyLeaseProperty,
  'employment_labor' => l10n.legalSpecialtyEmploymentLabor,
  'companies_partnerships' => l10n.legalSpecialtyCompanies,
  'tax_insurance' => l10n.legalSpecialtyTaxInsurance,
  'commercial_disputes_compensation' => l10n.legalSpecialtyCommercialDisputes,
  'drug_law_criminal' => l10n.legalSpecialtyDrugLaw,
  'general_civil' => l10n.legalSpecialtyGeneralCivil,
  'cv_writing' => l10n.legalSpecialtyCvWriting,
  'career_advice' => l10n.legalSpecialtyCareerAdvice,
  _ => l10n.legalSpecialtyOther,
};
