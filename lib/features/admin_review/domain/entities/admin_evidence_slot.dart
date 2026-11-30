enum AdminEvidenceSlot {
  cardFront,
  cardBack,
  selfie,
  certificate,
  idFront,
  idBack,
  license,
  facade,
  authorization,
  barFront,
  barBack,
  proof,
}

extension AdminEvidenceSlotData on AdminEvidenceSlot {
  String get fileName => switch (this) {
    AdminEvidenceSlot.cardFront => 'card-front.jpg',
    AdminEvidenceSlot.cardBack => 'card-back.jpg',
    AdminEvidenceSlot.selfie => 'selfie.jpg',
    AdminEvidenceSlot.certificate => 'certificate.jpg',
    AdminEvidenceSlot.idFront => 'id-front.jpg',
    AdminEvidenceSlot.idBack => 'id-back.jpg',
    AdminEvidenceSlot.license => 'license.jpg',
    AdminEvidenceSlot.facade => 'facade.jpg',
    AdminEvidenceSlot.authorization => 'authorization.jpg',
    AdminEvidenceSlot.barFront => 'bar-front.jpg',
    AdminEvidenceSlot.barBack => 'bar-back.jpg',
    AdminEvidenceSlot.proof => 'proof.jpg',
  };

  static List<AdminEvidenceSlot> forDocument(String documentType) =>
      documentType == 'enrollment_certificate'
      ? const [AdminEvidenceSlot.certificate, AdminEvidenceSlot.selfie]
      : const [
          AdminEvidenceSlot.cardFront,
          AdminEvidenceSlot.cardBack,
          AdminEvidenceSlot.selfie,
        ];

  static List<AdminEvidenceSlot> forPharmacyRelation(String relation) =>
      relation == 'lessee_partner'
      ? const [
          AdminEvidenceSlot.idFront,
          AdminEvidenceSlot.idBack,
          AdminEvidenceSlot.license,
          AdminEvidenceSlot.facade,
          AdminEvidenceSlot.authorization,
        ]
      : const [
          AdminEvidenceSlot.idFront,
          AdminEvidenceSlot.idBack,
          AdminEvidenceSlot.license,
          AdminEvidenceSlot.facade,
        ];

  static List<AdminEvidenceSlot> forConsultant() => const [
    AdminEvidenceSlot.barFront,
    AdminEvidenceSlot.barBack,
    AdminEvidenceSlot.selfie,
    AdminEvidenceSlot.proof,
  ];
}
