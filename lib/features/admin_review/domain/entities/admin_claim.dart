import 'package:equatable/equatable.dart';

class AdminClaim extends Equatable {
  const AdminClaim({
    required this.requestId,
    required this.userId,
    required this.kind,
    required this.documentType,
    required this.submittedAt,
    required this.submittedFullName,
    required this.registrationNumber,
    required this.branchId,
    required this.claimedExpiryDate,
    required this.challengeCode,
    required this.uploadBatchId,
    this.barGrade,
    this.barFirstRegistrationYear,
    this.proofYear,
  });

  final String requestId;
  final String userId;
  final String kind;
  final String documentType;
  final DateTime submittedAt;
  final String submittedFullName;
  final String? registrationNumber;
  final int? branchId;
  final DateTime? claimedExpiryDate;
  final String challengeCode;
  final String uploadBatchId;
  final String? barGrade;
  final int? barFirstRegistrationYear;
  final int? proofYear;

  @override
  List<Object?> get props => [requestId, documentType, submittedAt, branchId];
}
