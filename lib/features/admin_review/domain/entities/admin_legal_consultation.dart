import 'package:equatable/equatable.dart';

class AdminLegalConsultation extends Equatable {
  const AdminLegalConsultation({
    required this.id,
    required this.category,
    required this.urgency,
    required this.title,
    required this.description,
    required this.status,
    required this.ownerFullName,
    required this.ownerContactPhone,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.proposalsCount,
    required this.createdAtRaw,
    required this.createdAt,
    this.pharmacyName,
    this.reviewStars,
    this.reviewComment,
    this.reviewCreatedAt,
    this.matchedAt,
    this.completedAt,
  });

  final String id;
  final String category;
  final String urgency;
  final String title;
  final String description;
  final String status;
  final String ownerFullName;
  final String ownerContactPhone;
  final String governorateNameAr;
  final String governorateNameEn;
  final String? pharmacyName;
  final int proposalsCount;
  final int? reviewStars;
  final String? reviewComment;
  final DateTime? reviewCreatedAt;
  final String createdAtRaw;
  final DateTime createdAt;
  final DateTime? matchedAt;
  final DateTime? completedAt;

  @override
  List<Object?> get props => [
    id,
    category,
    urgency,
    title,
    description,
    status,
    ownerFullName,
    ownerContactPhone,
    governorateNameAr,
    governorateNameEn,
    pharmacyName,
    proposalsCount,
    reviewStars,
    reviewComment,
    reviewCreatedAt,
    createdAtRaw,
    createdAt,
    matchedAt,
    completedAt,
  ];
}

class AdminLegalProposal extends Equatable {
  const AdminLegalProposal({
    required this.id,
    required this.status,
    required this.message,
    required this.consultantFullName,
    required this.ratePiasters,
    required this.createdAt,
    this.consultantPhone,
  });

  final String id;
  final String status;
  final String message;
  final String consultantFullName;
  final String? consultantPhone;
  final int ratePiasters;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    status,
    message,
    consultantFullName,
    consultantPhone,
    ratePiasters,
    createdAt,
  ];
}
