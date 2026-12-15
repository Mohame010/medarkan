import 'package:equatable/equatable.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';

/// In-memory only. Never persisted, never logged.
/// Bound to the phone number entered when the form was submitted.
sealed class RegistrationDraft extends Equatable {
  const RegistrationDraft({
    required this.phone,
    required this.role,
    this.email,
    this.otpMethod = RegistrationOtpMethod.phone,
    this.password,
  });

  /// The normalized E.164 phone number this draft was created for.
  final String phone;
  final UserRole role;
  final String? email;
  final RegistrationOtpMethod otpMethod;
  final String? password;
}

final class PractitionerDraft extends RegistrationDraft {
  const PractitionerDraft({
    required super.phone,
    required super.role,
    super.email,
    super.otpMethod,
    super.password,
    required this.fullName,
    required this.governorateId,
    required this.universityId,
    required this.graduationYear,
  });

  final String fullName;
  final int governorateId;
  final int universityId;
  final int graduationYear;

  @override
  List<Object?> get props => [
    phone,
    role,
    fullName,
    governorateId,
    universityId,
    graduationYear,
    email,
    otpMethod,
    password,
  ];
}

final class PharmacyOwnerDraft extends RegistrationDraft {
  const PharmacyOwnerDraft({
    required super.phone,
    super.email,
    super.otpMethod,
    super.password,
    required this.pharmacyName,
    required this.licenseHolderName,
    required this.managerName,
    required this.licenseNumber,
    required this.governorateId,
    required this.address,
  }) : super(role: UserRole.pharmacyOwner);

  final String pharmacyName;
  final String licenseHolderName;
  final String managerName;
  final String licenseNumber;
  final int governorateId;
  final String address;

  /// The user's own full name for the owner role is the licenseHolderName.
  String get fullName => licenseHolderName;

  @override
  List<Object?> get props => [
    phone,
    role,
    pharmacyName,
    licenseHolderName,
    managerName,
    licenseNumber,
    governorateId,
    address,
    email,
    otpMethod,
    password,
  ];
}

final class LegalConsultantDraft extends RegistrationDraft {
  const LegalConsultantDraft({
    required super.phone,
    super.email,
    super.otpMethod,
    super.password,
    required this.fullName,
    required this.governorateId,
    required this.barRegistrationNumber,
    required this.barBranchId,
    required this.barGrade,
    required this.barFirstRegistrationYear,
    required this.specialties,
    required this.bio,
    required this.hourlyRatePiasters,
    required this.consent,
  }) : super(role: UserRole.legalConsultant);

  final String fullName;
  final int governorateId;
  final String barRegistrationNumber;
  final int barBranchId;
  final String barGrade;
  final int barFirstRegistrationYear;
  final List<String> specialties;
  final String bio;
  final int hourlyRatePiasters;
  final bool consent;

  @override
  List<Object?> get props => [
    phone,
    role,
    fullName,
    governorateId,
    barRegistrationNumber,
    barBranchId,
    barGrade,
    barFirstRegistrationYear,
    specialties,
    bio,
    hourlyRatePiasters,
    consent,
    email,
    otpMethod,
    password,
  ];
}
