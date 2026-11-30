import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

void main() {
  test(
    'all four stable role codes resolve without changing existing roles',
    () {
      expect(UserRole.fromCode('intern'), UserRole.intern);
      expect(UserRole.fromCode('pharmacist'), UserRole.pharmacist);
      expect(UserRole.fromCode('pharmacy_owner'), UserRole.pharmacyOwner);
      expect(UserRole.fromCode('legal_consultant'), UserRole.legalConsultant);
      expect(UserRole.fromCode('unknown'), isNull);
    },
  );

  test('home composition distinguishes every role', () {
    expect(const HomeState(roles: ['intern']).isPractitioner, isTrue);
    expect(const HomeState(roles: ['pharmacist']).isPharmacist, isTrue);
    expect(const HomeState(roles: ['pharmacy_owner']).isPharmacyOwner, isTrue);
    expect(
      const HomeState(roles: ['legal_consultant']).isLegalConsultant,
      isTrue,
    );
    expect(
      const HomeState(roles: ['legal_consultant']).isPractitioner,
      isFalse,
    );
  });

  test('consultant verification uses only the four isolated slots', () {
    expect(
      VerificationSlot.forDocument(VerificationDocumentType.consultantBar),
      const [
        VerificationSlot.barFront,
        VerificationSlot.barBack,
        VerificationSlot.selfie,
        VerificationSlot.proof,
      ],
    );
    expect(AdminReviewKindDescriptor.consultant.slotsFor('consultant_bar'), [
      AdminEvidenceSlot.barFront,
      AdminEvidenceSlot.barBack,
      AdminEvidenceSlot.selfie,
      AdminEvidenceSlot.proof,
    ]);
  });

  test('consultant admin reasons match the backend contract', () {
    expect(
      AdminReviewKindDescriptor.consultant.reasons,
      containsAll([
        AdminReviewReason.nameMismatch,
        AdminReviewReason.numberMismatch,
        AdminReviewReason.photoMismatch,
        AdminReviewReason.codeInvalid,
        AdminReviewReason.documentUnreadable,
        AdminReviewReason.documentSuspicious,
        AdminReviewReason.proofNotCurrent,
        AdminReviewReason.other,
      ]),
    );
    expect(AdminReviewReason.proofNotCurrent.code, 'proof_not_current');
  });
}
