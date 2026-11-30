import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';

class AdminPharmacyClaimModel extends AdminPharmacyClaim {
  const AdminPharmacyClaimModel({
    required super.requestId,
    required super.userId,
    required super.applicantRelation,
    required super.applicantIdType,
    required super.submittedAt,
    required super.pharmacyName,
    required super.licenseHolderName,
    required super.managerName,
    required super.licenseNumber,
    required super.governorateId,
    required super.governorateNameAr,
    required super.governorateNameEn,
    required super.address,
    required super.applicantFullName,
    required super.challengeCode,
    required super.uploadBatchId,
  });

  factory AdminPharmacyClaimModel.fromMap(Map<String, dynamic> map) {
    final snapshot = map['submitted_data'] as Map<String, dynamic>?;
    if (snapshot == null) throw const FormatException('invalid_response');
    return AdminPharmacyClaimModel(
      requestId: map['request_id'] as String,
      userId: map['user_id'] as String,
      applicantRelation: map['applicant_relation'] as String,
      applicantIdType: map['applicant_id_type'] as String,
      submittedAt: DateTime.parse(map['submitted_at'] as String),
      pharmacyName: snapshot['pharmacy_name'] as String,
      licenseHolderName: snapshot['license_holder_name'] as String,
      managerName: (snapshot['manager_name'] as String?) ?? '',
      licenseNumber: snapshot['license_number'] as String,
      governorateId: _integer(snapshot['governorate_id']),
      governorateNameAr: snapshot['governorate_name_ar'] as String?,
      governorateNameEn: snapshot['governorate_name_en'] as String?,
      address: snapshot['address'] as String,
      applicantFullName:
          (snapshot['applicant_full_name'] ?? map['applicant_full_name'])
              as String,
      challengeCode: map['challenge_code'] as String,
      uploadBatchId: map['upload_batch_id'] as String,
    );
  }

  static int _integer(Object? value) => switch (value) {
    int number => number,
    String text => int.parse(text),
    _ => throw const FormatException('invalid_response'),
  };
}
