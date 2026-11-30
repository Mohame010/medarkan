enum AdminReviewReason {
  nameMismatch,
  numberMismatch,
  photoMismatch,
  codeInvalid,
  documentUnreadable,
  documentSuspicious,
  documentExpired,
  applicantMismatch,
  licenseMismatch,
  facadeMismatch,
  authorizationMissing,
  proofNotCurrent,
  other,
}

extension AdminReviewReasonCode on AdminReviewReason {
  String get code => switch (this) {
    AdminReviewReason.nameMismatch => 'name_mismatch',
    AdminReviewReason.numberMismatch => 'number_mismatch',
    AdminReviewReason.photoMismatch => 'photo_mismatch',
    AdminReviewReason.codeInvalid => 'code_invalid',
    AdminReviewReason.documentUnreadable => 'document_unreadable',
    AdminReviewReason.documentSuspicious => 'document_suspicious',
    AdminReviewReason.documentExpired => 'document_expired',
    AdminReviewReason.applicantMismatch => 'applicant_mismatch',
    AdminReviewReason.licenseMismatch => 'license_mismatch',
    AdminReviewReason.facadeMismatch => 'facade_mismatch',
    AdminReviewReason.authorizationMissing => 'authorization_missing',
    AdminReviewReason.proofNotCurrent => 'proof_not_current',
    AdminReviewReason.other => 'other',
  };

  static AdminReviewReason? fromCode(String? code) => switch (code) {
    'name_mismatch' => AdminReviewReason.nameMismatch,
    'number_mismatch' => AdminReviewReason.numberMismatch,
    'photo_mismatch' => AdminReviewReason.photoMismatch,
    'code_invalid' => AdminReviewReason.codeInvalid,
    'document_unreadable' => AdminReviewReason.documentUnreadable,
    'document_suspicious' => AdminReviewReason.documentSuspicious,
    'document_expired' => AdminReviewReason.documentExpired,
    'applicant_mismatch' => AdminReviewReason.applicantMismatch,
    'license_mismatch' => AdminReviewReason.licenseMismatch,
    'facade_mismatch' => AdminReviewReason.facadeMismatch,
    'authorization_missing' => AdminReviewReason.authorizationMissing,
    'proof_not_current' => AdminReviewReason.proofNotCurrent,
    'other' => AdminReviewReason.other,
    _ => null,
  };
}
