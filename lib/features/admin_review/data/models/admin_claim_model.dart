import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';

class AdminClaimModel extends AdminClaim {
  const AdminClaimModel({
    required super.requestId,
    required super.userId,
    required super.kind,
    required super.documentType,
    required super.submittedAt,
    required super.submittedFullName,
    required super.registrationNumber,
    required super.branchId,
    required super.claimedExpiryDate,
    required super.challengeCode,
    required super.uploadBatchId,
    super.barGrade,
    super.barFirstRegistrationYear,
    super.proofYear,
  });

  factory AdminClaimModel.fromMap(Map<String, dynamic> map) => AdminClaimModel(
    requestId: map['request_id'] as String,
    userId: map['user_id'] as String,
    kind: map['kind'] as String,
    documentType: map['document_type'] as String,
    submittedAt: DateTime.parse(map['submitted_at'] as String),
    submittedFullName: map['submitted_full_name'] as String,
    registrationNumber: map['registration_number'] as String?,
    branchId: (map['branch_id'] as num?)?.toInt(),
    claimedExpiryDate: _date(map['claimed_expiry_date'] as String?),
    challengeCode: map['challenge_code'] as String,
    uploadBatchId: map['upload_batch_id'] as String,
    barGrade: map['bar_grade'] as String?,
    barFirstRegistrationYear:
        (map['bar_first_registration_year'] as num?)?.toInt(),
    proofYear: (map['proof_year'] as num?)?.toInt(),
  );

  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.parse(value);
}
