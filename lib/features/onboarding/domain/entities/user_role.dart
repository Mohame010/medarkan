enum UserRole {
  intern('intern'),
  pharmacist('pharmacist'),
  pharmacyOwner('pharmacy_owner'),
  legalConsultant('legal_consultant');

  const UserRole(this.code);

  final String code;

  static UserRole? fromCode(String? code) {
    if (code == null) return null;
    return switch (code) {
      'intern' => UserRole.intern,
      'pharmacist' => UserRole.pharmacist,
      'pharmacy_owner' => UserRole.pharmacyOwner,
      'legal_consultant' => UserRole.legalConsultant,
      _ => null,
    };
  }
}
