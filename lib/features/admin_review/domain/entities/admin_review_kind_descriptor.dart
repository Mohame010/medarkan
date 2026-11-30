import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';

enum AdminReviewKind { practitioner, pharmacy, consultant }

class AdminReviewKindDescriptor {
  const AdminReviewKindDescriptor._(this.kind);

  static const practitioner = AdminReviewKindDescriptor._(
    AdminReviewKind.practitioner,
  );
  static const pharmacy = AdminReviewKindDescriptor._(AdminReviewKind.pharmacy);
  static const consultant = AdminReviewKindDescriptor._(
    AdminReviewKind.consultant,
  );

  final AdminReviewKind kind;

  static const effectiveLease = Duration(minutes: 19, seconds: 30);
  static const urgentLeaseThreshold = Duration(minutes: 2);
  static const checklistCount = 5;

  AdminEvidenceSlot get challengeSlot => switch (kind) {
    AdminReviewKind.practitioner => AdminEvidenceSlot.selfie,
    AdminReviewKind.pharmacy => AdminEvidenceSlot.facade,
    AdminReviewKind.consultant => AdminEvidenceSlot.selfie,
  };

  List<AdminEvidenceSlot> slotsFor(String variant) => switch (kind) {
    AdminReviewKind.practitioner => AdminEvidenceSlotData.forDocument(variant),
    AdminReviewKind.pharmacy => AdminEvidenceSlotData.forPharmacyRelation(
      variant,
    ),
    AdminReviewKind.consultant => AdminEvidenceSlotData.forConsultant(),
  };

  List<AdminReviewReason> get reasons => switch (kind) {
    AdminReviewKind.practitioner => const [
      AdminReviewReason.nameMismatch,
      AdminReviewReason.numberMismatch,
      AdminReviewReason.photoMismatch,
      AdminReviewReason.codeInvalid,
      AdminReviewReason.documentUnreadable,
      AdminReviewReason.documentSuspicious,
      AdminReviewReason.documentExpired,
      AdminReviewReason.other,
    ],
    AdminReviewKind.pharmacy => const [
      AdminReviewReason.applicantMismatch,
      AdminReviewReason.licenseMismatch,
      AdminReviewReason.facadeMismatch,
      AdminReviewReason.codeInvalid,
      AdminReviewReason.documentUnreadable,
      AdminReviewReason.documentSuspicious,
      AdminReviewReason.authorizationMissing,
      AdminReviewReason.other,
    ],
    AdminReviewKind.consultant => const [
      AdminReviewReason.nameMismatch,
      AdminReviewReason.numberMismatch,
      AdminReviewReason.photoMismatch,
      AdminReviewReason.codeInvalid,
      AdminReviewReason.documentUnreadable,
      AdminReviewReason.documentSuspicious,
      AdminReviewReason.proofNotCurrent,
      AdminReviewReason.other,
    ],
  };
}
