import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';

class AdminQueueItemModel extends AdminQueueItem {
  const AdminQueueItemModel({
    required super.requestId,
    required super.kind,
    required super.documentType,
    required super.submittedAt,
    required super.submittedFullName,
    required super.registrationNumber,
    required super.branchNameAr,
    required super.branchNameEn,
    required super.claimedExpiryDate,
    required super.claimedByMe,
    required super.claimedByOther,
    required super.duplicateClaimsCount,
    required super.numberAlreadyVerified,
  });

  factory AdminQueueItemModel.fromMap(Map<String, dynamic> map) =>
      AdminQueueItemModel(
        requestId: map['request_id'] as String,
        kind: map['kind'] as String,
        documentType: map['document_type'] as String,
        submittedAt: DateTime.parse(map['submitted_at'] as String),
        submittedFullName: map['submitted_full_name'] as String,
        registrationNumber: map['registration_number'] as String?,
        branchNameAr: map['branch_name_ar'] as String?,
        branchNameEn: map['branch_name_en'] as String?,
        claimedExpiryDate: _date(map['claimed_expiry_date'] as String?),
        claimedByMe: map['claimed_by_me'] as bool? ?? false,
        claimedByOther: map['claimed_by_other'] as bool? ?? false,
        duplicateClaimsCount:
            (map['duplicate_claims_count'] as num?)?.toInt() ?? 0,
        numberAlreadyVerified: map['number_already_verified'] as bool? ?? false,
      );

  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.parse(value);
}
