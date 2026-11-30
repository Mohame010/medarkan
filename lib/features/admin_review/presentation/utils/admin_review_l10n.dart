import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';

String adminErrorMessage(AppLocalizations l10n, String? code) => switch (code) {
  'forbidden' => l10n.adminErrorForbidden,
  'request_not_found' => l10n.adminErrorRequestNotFound,
  'invalid_state' => l10n.adminErrorInvalidState,
  'already_claimed' => l10n.adminClaimConflict,
  'not_claimed_by_you' => l10n.adminErrorNotClaimed,
  'cannot_review_own' => l10n.adminOwnRequest,
  'invalid_decision' => l10n.adminErrorInvalidDecision,
  'invalid_reason' => l10n.adminErrorInvalidReason,
  'registration_number_taken' => l10n.adminErrorNumberTaken,
  'invalid_expiry' => l10n.adminErrorInvalidExpiry,
  'license_taken' => l10n.adminErrorLicenseTaken,
  'network' => l10n.adminMfaOffline,
  _ => l10n.adminErrorGeneric,
};

String adminReasonLabel(
  AppLocalizations l10n,
  AdminReviewReason reason,
) => switch (reason) {
  AdminReviewReason.nameMismatch => l10n.adminReasonNameMismatch,
  AdminReviewReason.numberMismatch => l10n.adminReasonNumberMismatch,
  AdminReviewReason.photoMismatch => l10n.adminReasonPhotoMismatch,
  AdminReviewReason.codeInvalid => l10n.adminReasonCodeInvalid,
  AdminReviewReason.documentUnreadable => l10n.adminReasonDocumentUnreadable,
  AdminReviewReason.documentSuspicious => l10n.adminReasonDocumentSuspicious,
  AdminReviewReason.documentExpired => l10n.adminReasonDocumentExpired,
  AdminReviewReason.applicantMismatch => l10n.adminReasonApplicantMismatch,
  AdminReviewReason.licenseMismatch => l10n.adminReasonLicenseMismatch,
  AdminReviewReason.facadeMismatch => l10n.adminReasonFacadeMismatch,
  AdminReviewReason.authorizationMissing =>
    l10n.adminReasonAuthorizationMissing,
  AdminReviewReason.proofNotCurrent => l10n.adminReasonProofNotCurrent,
  AdminReviewReason.other => l10n.adminReasonOther,
};

String adminReasonCodeLabel(AppLocalizations l10n, String? code) {
  final reason = AdminReviewReasonCode.fromCode(code);
  return reason == null
      ? l10n.adminReasonOther
      : adminReasonLabel(l10n, reason);
}

String adminDecisionLabel(AppLocalizations l10n, AdminDecision decision) =>
    switch (decision) {
      AdminDecision.approve => l10n.adminApprove,
      AdminDecision.needsResubmission => l10n.adminRequestResubmission,
      AdminDecision.reject => l10n.adminReject,
    };

String adminSlotLabel(AppLocalizations l10n, AdminEvidenceSlot slot) =>
    switch (slot) {
      AdminEvidenceSlot.cardFront => l10n.verificationSlotCardFront,
      AdminEvidenceSlot.cardBack => l10n.verificationSlotCardBack,
      AdminEvidenceSlot.selfie => l10n.verificationSlotSelfie,
      AdminEvidenceSlot.certificate => l10n.verificationSlotCertificate,
      AdminEvidenceSlot.idFront => l10n.adminPharmacyEvidenceIdFront,
      AdminEvidenceSlot.idBack => l10n.adminPharmacyEvidenceIdBack,
      AdminEvidenceSlot.license => l10n.adminPharmacyEvidenceLicense,
      AdminEvidenceSlot.facade => l10n.adminPharmacyEvidenceFacade,
      AdminEvidenceSlot.authorization =>
        l10n.adminPharmacyEvidenceAuthorization,
      AdminEvidenceSlot.barFront => l10n.consultantSlotBarFront,
      AdminEvidenceSlot.barBack => l10n.consultantSlotBarBack,
      AdminEvidenceSlot.proof => l10n.consultantSlotProof,
    };

String adminPharmacyRelationLabel(AppLocalizations l10n, String code) =>
    switch (code) {
      'license_holder' => l10n.adminPharmacyRelationLicenseHolder,
      'manager' => l10n.adminPharmacyRelationManager,
      'lessee_partner' => l10n.adminPharmacyRelationLesseePartner,
      _ => l10n.adminValueUnavailable,
    };

String adminPharmacyIdTypeLabel(AppLocalizations l10n, String code) =>
    switch (code) {
      'syndicate_card' => l10n.adminPharmacyIdSyndicateCard,
      'national_id' => l10n.adminPharmacyIdNationalId,
      _ => l10n.adminValueUnavailable,
    };
