import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';

class VerificationRequestModel extends VerificationRequest {
  const VerificationRequestModel({
    required super.id,
    required super.userId,
    required super.kind,
    required super.documentType,
    required super.status,
    required super.registrationNumber,
    required super.branchId,
    required super.claimedExpiryDate,
    required super.uploadBatchId,
    required super.challengeCode,
    required super.challengeExpiresAt,
    required super.submittedAt,
    super.reasonCode,
    super.createdAt,
    super.updatedAt,
  });

  factory VerificationRequestModel.fromMap(Map<String, dynamic> map) {
    final type = VerificationDocumentType.fromCode(
      map['document_type'] as String?,
    );
    if (type == null) throw const FormatException('invalid_document_type');
    return VerificationRequestModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      kind: map['kind'] as String,
      documentType: type,
      status: map['status'] as String,
      registrationNumber: map['registration_number'] as String?,
      branchId: (map['branch_id'] as num?)?.toInt(),
      claimedExpiryDate: _parseDate(map['claimed_expiry_date'] as String?),
      uploadBatchId: map['upload_batch_id'] as String,
      challengeCode: map['challenge_code'] as String,
      challengeExpiresAt: DateTime.parse(map['challenge_expires_at'] as String),
      submittedAt: _parseDateTime(map['submitted_at'] as String?),
      reasonCode: map['reason_code'] as String?,
      createdAt: _parseDateTime(map['created_at'] as String?),
      updatedAt: _parseDateTime(map['updated_at'] as String?),
    );
  }

  factory VerificationRequestModel.fromConsultantMap(
    Map<String, dynamic> map,
  ) {
    final proofYear = (map['proof_year'] as num).toInt();
    return VerificationRequestModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      kind: 'consultant',
      documentType: VerificationDocumentType.consultantBar,
      status: map['status'] as String,
      registrationNumber: map['bar_registration_number'] as String?,
      branchId: (map['bar_branch_id'] as num?)?.toInt(),
      claimedExpiryDate: DateTime(proofYear, 12, 31),
      uploadBatchId: map['upload_batch_id'] as String,
      challengeCode: map['challenge_code'] as String,
      challengeExpiresAt: DateTime.parse(map['challenge_expires_at'] as String),
      submittedAt: _parseDateTime(map['submitted_at'] as String?),
      reasonCode: map['reason_code'] as String?,
      createdAt: _parseDateTime(map['created_at'] as String?),
      updatedAt: _parseDateTime(map['updated_at'] as String?),
    );
  }

  static DateTime? _parseDate(String? value) =>
      value == null ? null : DateTime.parse(value);

  static DateTime? _parseDateTime(String? value) =>
      value == null ? null : DateTime.parse(value);
}
