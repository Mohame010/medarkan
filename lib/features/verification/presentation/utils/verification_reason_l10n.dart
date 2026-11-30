import 'package:medarkan/core/l10n/l10n.dart';

bool shouldShowVerificationReason(String status) =>
    status == 'rejected' || status == 'needs_resubmission';

String verificationReasonMessage(AppLocalizations l10n, String? code) =>
    switch (code) {
      'name_mismatch' => l10n.verificationReasonNameMismatch,
      'number_mismatch' => l10n.verificationReasonNumberMismatch,
      'photo_mismatch' => l10n.verificationReasonPhotoMismatch,
      'code_invalid' => l10n.verificationReasonCodeInvalid,
      'document_unreadable' => l10n.verificationReasonDocumentUnreadable,
      'document_suspicious' => l10n.verificationReasonDocumentSuspicious,
      'document_expired' => l10n.verificationReasonDocumentExpired,
      'proof_not_current' => l10n.consultantReasonProofNotCurrent,
      'other' => l10n.verificationReasonOther,
      _ => l10n.verificationReasonFallback,
    };
