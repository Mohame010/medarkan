import 'package:equatable/equatable.dart';

class AdminQueueItem extends Equatable {
  const AdminQueueItem({
    required this.requestId,
    required this.kind,
    required this.documentType,
    required this.submittedAt,
    required this.submittedFullName,
    required this.registrationNumber,
    required this.branchNameAr,
    required this.branchNameEn,
    required this.claimedExpiryDate,
    required this.claimedByMe,
    required this.claimedByOther,
    required this.duplicateClaimsCount,
    required this.numberAlreadyVerified,
  });

  final String requestId;
  final String kind;
  final String documentType;
  final DateTime submittedAt;
  final String submittedFullName;
  final String? registrationNumber;
  final String? branchNameAr;
  final String? branchNameEn;
  final DateTime? claimedExpiryDate;
  final bool claimedByMe;
  final bool claimedByOther;
  final int duplicateClaimsCount;
  final bool numberAlreadyVerified;

  String? branchName(String languageCode) =>
      languageCode == 'ar' ? branchNameAr : branchNameEn;

  @override
  List<Object?> get props => [
    requestId,
    kind,
    documentType,
    submittedAt,
    submittedFullName,
    registrationNumber,
    branchNameAr,
    branchNameEn,
    claimedExpiryDate,
    claimedByMe,
    claimedByOther,
    duplicateClaimsCount,
    numberAlreadyVerified,
  ];
}
