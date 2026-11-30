import 'package:equatable/equatable.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

class VerificationRequest extends Equatable {
  const VerificationRequest({
    required this.id,
    required this.userId,
    required this.kind,
    required this.documentType,
    required this.status,
    required this.registrationNumber,
    required this.branchId,
    required this.claimedExpiryDate,
    required this.uploadBatchId,
    required this.challengeCode,
    required this.challengeExpiresAt,
    required this.submittedAt,
    this.reasonCode,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String kind;
  final VerificationDocumentType documentType;
  final String status;
  final String? registrationNumber;
  final int? branchId;
  final DateTime? claimedExpiryDate;
  final String uploadBatchId;
  final String challengeCode;
  final DateTime challengeExpiresAt;
  final DateTime? submittedAt;
  final String? reasonCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isDraft => status == 'draft';
  bool get isPending => status == 'pending';
  bool get isRestartable =>
      status == 'rejected' || status == 'needs_resubmission';

  int? get claimedExpiryYear => claimedExpiryDate?.year;

  @override
  List<Object?> get props => [
    id,
    userId,
    kind,
    documentType,
    status,
    registrationNumber,
    branchId,
    claimedExpiryDate,
    uploadBatchId,
    challengeCode,
    challengeExpiresAt,
    submittedAt,
    reasonCode,
  ];
}
