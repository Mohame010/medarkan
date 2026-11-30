import 'package:equatable/equatable.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';

enum PharmacyApplicantRelation {
  licenseHolder('license_holder'),
  manager('manager'),
  lesseePartner('lessee_partner');

  const PharmacyApplicantRelation(this.code);
  final String code;

  static PharmacyApplicantRelation? fromCode(String? code) => switch (code) {
    'license_holder' => licenseHolder,
    'manager' => manager,
    'lessee_partner' => lesseePartner,
    _ => null,
  };
}

enum PharmacyApplicantIdType {
  syndicateCard('syndicate_card'),
  nationalId('national_id');

  const PharmacyApplicantIdType(this.code);
  final String code;

  static PharmacyApplicantIdType? fromCode(String? code) => switch (code) {
    'syndicate_card' => syndicateCard,
    'national_id' => nationalId,
    _ => null,
  };
}

enum PharmacyEvidenceSlot implements VerificationEvidenceSlot {
  idFront('id-front.jpg'),
  idBack('id-back.jpg'),
  license('license.jpg'),
  facade('facade.jpg', showChallengeInCamera: true),
  authorization('authorization.jpg');

  const PharmacyEvidenceSlot(
    this.fileName, {
    this.showChallengeInCamera = false,
  });

  @override
  final String fileName;
  @override
  final bool showChallengeInCamera;
  @override
  bool get useFrontCamera => false;
  @override
  String get key => name;

  static List<PharmacyEvidenceSlot> forRelation(
    PharmacyApplicantRelation relation,
  ) => relation == PharmacyApplicantRelation.lesseePartner
      ? const [idFront, idBack, license, facade, authorization]
      : const [idFront, idBack, license, facade];
}

class PharmacyVerificationRequest extends Equatable {
  const PharmacyVerificationRequest({
    required this.id,
    required this.pharmacyId,
    required this.userId,
    required this.relation,
    required this.idType,
    required this.applicantFullName,
    required this.status,
    required this.uploadBatchId,
    required this.challengeCode,
    required this.challengeExpiresAt,
    required this.submittedAt,
    required this.reasonCode,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String pharmacyId;
  final String userId;
  final PharmacyApplicantRelation relation;
  final PharmacyApplicantIdType idType;
  final String applicantFullName;
  final String status;
  final String uploadBatchId;
  final String challengeCode;
  final DateTime challengeExpiresAt;
  final DateTime? submittedAt;
  final String? reasonCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOpen =>
      const {'draft', 'pending', 'needs_resubmission'}.contains(status);

  @override
  List<Object?> get props => [
    id,
    pharmacyId,
    userId,
    relation,
    idType,
    applicantFullName,
    status,
    uploadBatchId,
    challengeCode,
    challengeExpiresAt,
    submittedAt,
    reasonCode,
    createdAt,
    updatedAt,
  ];
}

class PharmacyVerificationSession extends Equatable {
  const PharmacyVerificationSession({
    required this.requestId,
    required this.challengeCode,
    required this.challengeExpiresAt,
    required this.uploadBatchId,
  });

  final String requestId;
  final String challengeCode;
  final DateTime challengeExpiresAt;
  final String uploadBatchId;

  @override
  List<Object?> get props => [
    requestId,
    challengeCode,
    challengeExpiresAt,
    uploadBatchId,
  ];
}
