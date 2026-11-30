import 'package:equatable/equatable.dart';

class AdminPharmacyClaim extends Equatable {
  const AdminPharmacyClaim({
    required this.requestId,
    required this.userId,
    required this.applicantRelation,
    required this.applicantIdType,
    required this.submittedAt,
    required this.pharmacyName,
    required this.licenseHolderName,
    required this.managerName,
    required this.licenseNumber,
    required this.governorateId,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.address,
    required this.applicantFullName,
    required this.challengeCode,
    required this.uploadBatchId,
  });

  final String requestId;
  final String userId;
  final String applicantRelation;
  final String applicantIdType;
  final DateTime submittedAt;
  final String pharmacyName;
  final String licenseHolderName;
  final String managerName;
  final String licenseNumber;
  final int governorateId;
  final String? governorateNameAr;
  final String? governorateNameEn;
  final String address;
  final String applicantFullName;
  final String challengeCode;
  final String uploadBatchId;

  String? governorateName(String languageCode) =>
      languageCode == 'ar' ? governorateNameAr : governorateNameEn;

  @override
  List<Object?> get props => [
    requestId,
    applicantRelation,
    applicantIdType,
    submittedAt,
    governorateId,
  ];
}
