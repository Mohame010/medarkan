import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';

class PharmacyVerificationRequestModel extends PharmacyVerificationRequest {
  const PharmacyVerificationRequestModel({
    required super.id,
    required super.pharmacyId,
    required super.userId,
    required super.relation,
    required super.idType,
    required super.applicantFullName,
    required super.status,
    required super.uploadBatchId,
    required super.challengeCode,
    required super.challengeExpiresAt,
    required super.submittedAt,
    required super.reasonCode,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PharmacyVerificationRequestModel.fromMap(Map<String, dynamic> map) {
    final relation = PharmacyApplicantRelation.fromCode(
      map['applicant_relation'] as String?,
    );
    final idType = PharmacyApplicantIdType.fromCode(
      map['applicant_id_type'] as String?,
    );
    if (relation == null || idType == null) {
      throw const FormatException('invalid_verification_request');
    }
    return PharmacyVerificationRequestModel(
      id: map['id'] as String,
      pharmacyId: map['pharmacy_id'] as String,
      userId: map['user_id'] as String,
      relation: relation,
      idType: idType,
      applicantFullName: map['applicant_full_name'] as String,
      status: map['status'] as String,
      uploadBatchId: map['upload_batch_id'] as String,
      challengeCode: map['challenge_code'] as String,
      challengeExpiresAt: DateTime.parse(map['challenge_expires_at'] as String),
      submittedAt: _date(map['submitted_at'] as String?),
      reasonCode: map['reason_code'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.parse(value);
}
