import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

extension VerificationDocumentTypeL10nX on VerificationDocumentType {
  String label(AppLocalizations l10n) {
    return switch (this) {
      VerificationDocumentType.syndicateCard =>
        l10n.verificationDocTypeSyndicateCard,
      // Legacy value: kept for old requests, but hidden from the selector.
      VerificationDocumentType.internCard => l10n.verificationDocTypeInternCard,
      VerificationDocumentType.enrollmentCertificate =>
        l10n.verificationDocTypeEnrollmentCert,
      VerificationDocumentType.consultantBar => l10n.consultantBarDocument,
    };
  }
}

extension VerificationSlotL10nX on VerificationSlot {
  String title(AppLocalizations l10n) {
    return switch (this) {
      VerificationSlot.cardFront => l10n.verificationSlotCardFront,
      VerificationSlot.cardBack => l10n.verificationSlotCardBack,
      VerificationSlot.selfie => l10n.verificationSlotSelfie,
      VerificationSlot.certificate => l10n.verificationSlotCertificate,
      VerificationSlot.barFront => l10n.consultantSlotBarFront,
      VerificationSlot.barBack => l10n.consultantSlotBarBack,
      VerificationSlot.proof => l10n.consultantSlotProof,
    };
  }

  String description(AppLocalizations l10n) {
    return switch (this) {
      VerificationSlot.cardFront => l10n.verificationSlotCardFrontDesc,
      VerificationSlot.cardBack => l10n.verificationSlotCardBackDesc,
      VerificationSlot.selfie => l10n.verificationSlotSelfieDesc,
      VerificationSlot.certificate => l10n.verificationSlotCertificateDesc,
      VerificationSlot.barFront => l10n.consultantSlotBarFrontDesc,
      VerificationSlot.barBack => l10n.consultantSlotBarBackDesc,
      VerificationSlot.proof => l10n.consultantSlotProofDesc,
    };
  }
}
