import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';

class AdminPharmacyQueueItemModel extends AdminPharmacyQueueItem {
  const AdminPharmacyQueueItemModel({
    required super.requestId,
    required super.applicantRelation,
    required super.applicantIdType,
    required super.submittedAt,
    required super.pharmacyName,
    required super.claimedByMe,
    required super.claimedByOther,
    required super.duplicateClaimsCount,
    required super.licenseAlreadyVerified,
  });

  factory AdminPharmacyQueueItemModel.fromMap(
    Map<String, dynamic> map,
  ) => AdminPharmacyQueueItemModel(
    requestId: map['request_id'] as String,
    applicantRelation: map['applicant_relation'] as String,
    applicantIdType: map['applicant_id_type'] as String,
    submittedAt: DateTime.parse(map['submitted_at'] as String),
    pharmacyName: map['pharmacy_name'] as String,
    claimedByMe: map['claimed_by_me'] as bool? ?? false,
    claimedByOther: map['claimed_by_other'] as bool? ?? false,
    duplicateClaimsCount: (map['duplicate_claims_count'] as num?)?.toInt() ?? 0,
    licenseAlreadyVerified: map['license_already_verified'] as bool? ?? false,
  );
}
