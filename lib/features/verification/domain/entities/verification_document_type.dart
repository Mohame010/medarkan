import 'package:equatable/equatable.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';

enum VerificationDocumentType {
  syndicateCard('syndicate_card'),
  // Legacy value kept so existing verification requests can still be read.
  // It is intentionally not returned from allowedForRoles or shown in the UI.
  internCard('intern_card'),
  enrollmentCertificate('enrollment_certificate'),
  consultantBar('consultant_bar');

  const VerificationDocumentType(this.code);

  final String code;

  bool get isCard => this != enrollmentCertificate;
  bool get requiresSyndicateDetails => this == syndicateCard;

  static VerificationDocumentType? fromCode(String? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }

  static List<VerificationDocumentType> allowedForRoles(List<String> roles) {
    if (roles.contains('pharmacist')) {
      return const [syndicateCard];
    }
    if (roles.contains('intern')) {
      return const [
        // internCard,
        enrollmentCertificate,
      ];
    }
    return const [];
  }
}

enum VerificationSlot implements VerificationEvidenceSlot {
  cardFront('card-front.jpg'),
  cardBack('card-back.jpg'),
  selfie('selfie.jpg', useFrontCamera: true, showChallengeInCamera: true),
  certificate('certificate.jpg'),
  barFront('bar-front.jpg'),
  barBack('bar-back.jpg'),
  proof('proof.jpg', showChallengeInCamera: true);

  const VerificationSlot(
    this.fileName, {
    this.useFrontCamera = false,
    this.showChallengeInCamera = false,
  });

  @override
  final String fileName;
  @override
  final bool useFrontCamera;
  @override
  final bool showChallengeInCamera;
  @override
  String get key => name;

  static List<VerificationSlot> forDocument(VerificationDocumentType type) {
    return switch (type) {
      VerificationDocumentType.syndicateCard ||
      VerificationDocumentType.internCard => const [
        cardFront,
        cardBack,
        selfie,
      ],
      VerificationDocumentType.enrollmentCertificate => const [
        certificate,
        selfie,
      ],
      VerificationDocumentType.consultantBar => const [
        barFront,
        barBack,
        selfie,
        proof,
      ],
    };
  }
}

class VerificationDocument extends Equatable {
  const VerificationDocument({
    required this.type,
    required this.registrationNumber,
    required this.branchId,
    required this.claimedExpiryDate,
    required this.claimedExpiryYear,
    this.renew = false,
  });

  final VerificationDocumentType type;
  final String? registrationNumber;
  final int? branchId;
  final DateTime? claimedExpiryDate;
  final int? claimedExpiryYear;
  final bool renew;

  factory VerificationDocument.fromRequest(dynamic request) =>
      VerificationDocument(
        type: request.documentType,
        registrationNumber: request.registrationNumber,
        branchId: request.branchId,
        claimedExpiryDate: request.claimedExpiryDate,
        claimedExpiryYear: request.claimedExpiryYear,
      );

  @override
  List<Object?> get props => [
    type,
    registrationNumber,
    branchId,
    claimedExpiryDate,
    claimedExpiryYear,
    renew,
  ];
}

enum VerificationKind { practitioner, consultant }
