import 'package:equatable/equatable.dart';

class LegalOwnerEntitlements extends Equatable {
  const LegalOwnerEntitlements({
    required this.canCreate,
    required this.dailyRemaining,
    required this.openRemaining,
    required this.directRemaining,
    required this.phoneRequired,
  });
  final bool canCreate;
  final int dailyRemaining;
  final int openRemaining;
  final int directRemaining;
  final bool phoneRequired;
  @override
  List<Object?> get props => [
    canCreate,
    dailyRemaining,
    openRemaining,
    directRemaining,
    phoneRequired,
  ];
}

class LegalOwnerRequest extends Equatable {
  const LegalOwnerRequest({
    required this.id,
    required this.category,
    required this.urgency,
    required this.title,
    required this.description,
    required this.governorateId,
    required this.status,
    required this.attachmentCount,
    required this.publishedAtRaw,
    required this.expiresAt,
    required this.createdAtRaw,
    this.pharmacyId,
    this.targetConsultantId,
    this.completedAt,
  });
  final String id,
      category,
      urgency,
      title,
      description,
      status,
      publishedAtRaw,
      createdAtRaw;
  final int governorateId, attachmentCount;
  final DateTime? expiresAt, completedAt;
  final String? pharmacyId, targetConsultantId;
  @override
  List<Object?> get props => [
    id,
    category,
    urgency,
    title,
    description,
    governorateId,
    status,
    attachmentCount,
    publishedAtRaw,
    expiresAt,
    createdAtRaw,
    pharmacyId,
    targetConsultantId,
    completedAt,
  ];
}

class LegalOwnerProposal extends Equatable {
  const LegalOwnerProposal({
    required this.id,
    required this.status,
    required this.message,
    required this.fullName,
    required this.years,
    required this.ratingAvg,
    required this.ratingCount,
    required this.isNew,
    required this.ratePiasters,
    required this.specialties,
    required this.createdAtRaw,
  });
  final String id, status, message, fullName, createdAtRaw;
  final int years, ratingCount, ratePiasters;
  final double ratingAvg;
  final bool isNew;
  final List<String> specialties;
  @override
  List<Object?> get props => [
    id,
    status,
    message,
    fullName,
    years,
    ratingAvg,
    ratingCount,
    isNew,
    ratePiasters,
    specialties,
    createdAtRaw,
  ];
}

class LegalDirectoryConsultant extends Equatable {
  const LegalDirectoryConsultant({
    required this.id,
    required this.fullName,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.bio,
    required this.ratePiasters,
    required this.years,
    required this.ratingAvg,
    required this.ratingCount,
    required this.isNew,
    required this.specialties,
  });
  final String id, fullName, governorateNameAr, governorateNameEn, bio;
  final int ratePiasters, years, ratingCount;
  final double ratingAvg;
  final bool isNew;
  final List<String> specialties;
  @override
  List<Object?> get props => [
    id,
    fullName,
    governorateNameAr,
    governorateNameEn,
    bio,
    ratePiasters,
    years,
    ratingAvg,
    ratingCount,
    isNew,
    specialties,
  ];
}

class LegalDirectoryReview extends Equatable {
  const LegalDirectoryReview({
    required this.requestId,
    required this.stars,
    required this.comment,
    required this.reviewerFirstName,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.createdAtRaw,
  });
  final String requestId,
      comment,
      reviewerFirstName,
      governorateNameAr,
      governorateNameEn,
      createdAtRaw;
  final int stars;
  @override
  List<Object?> get props => [
    requestId,
    stars,
    comment,
    reviewerFirstName,
    governorateNameAr,
    governorateNameEn,
    createdAtRaw,
  ];
}

class LegalOwnerFilters extends Equatable {
  const LegalOwnerFilters({this.status});
  final String? status;
  @override
  List<Object?> get props => [status];
}
