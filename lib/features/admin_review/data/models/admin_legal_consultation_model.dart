import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';

abstract final class AdminLegalConsultationModel {
  static AdminLegalConsultation fromMap(Map<String, dynamic> row) {
    final createdAtRaw = row['created_at'] as String;
    return AdminLegalConsultation(
      id: row['request_id'] as String,
      category: row['category'] as String,
      urgency: row['urgency'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      status: row['status'] as String,
      ownerFullName: row['owner_full_name'] as String,
      ownerContactPhone: row['owner_contact_phone'] as String,
      governorateNameAr: row['governorate_name_ar'] as String,
      governorateNameEn: row['governorate_name_en'] as String,
      pharmacyName: row['pharmacy_name'] as String?,
      proposalsCount: (row['proposals_count'] as num?)?.toInt() ?? 0,
      reviewStars: (row['review_stars'] as num?)?.toInt(),
      reviewComment: row['review_comment'] as String?,
      reviewCreatedAt: _parseDate(row['review_created_at']),
      createdAtRaw: createdAtRaw,
      createdAt: DateTime.parse(createdAtRaw),
      matchedAt: _parseDate(row['matched_at']),
      completedAt: _parseDate(row['completed_at']),
    );
  }

  static AdminLegalProposal proposalFromMap(Map<String, dynamic> row) =>
      AdminLegalProposal(
        id: row['proposal_id'] as String,
        status: row['status'] as String,
        message: row['message'] as String,
        consultantFullName: row['consultant_full_name'] as String? ?? '',
        consultantPhone: row['consultant_phone'] as String?,
        ratePiasters: (row['rate_snapshot_piasters'] as num).toInt(),
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static DateTime? _parseDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
