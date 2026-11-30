import 'package:equatable/equatable.dart';

class AdminPharmacyQueueItem extends Equatable {
  const AdminPharmacyQueueItem({
    required this.requestId,
    required this.applicantRelation,
    required this.applicantIdType,
    required this.submittedAt,
    required this.pharmacyName,
    required this.claimedByMe,
    required this.claimedByOther,
    required this.duplicateClaimsCount,
    required this.licenseAlreadyVerified,
  });

  final String requestId;
  final String applicantRelation;
  final String applicantIdType;
  final DateTime submittedAt;
  final String pharmacyName;
  final bool claimedByMe;
  final bool claimedByOther;
  final int duplicateClaimsCount;
  final bool licenseAlreadyVerified;

  @override
  List<Object?> get props => [
    requestId,
    applicantRelation,
    applicantIdType,
    submittedAt,
    claimedByMe,
    claimedByOther,
    duplicateClaimsCount,
    licenseAlreadyVerified,
  ];
}
