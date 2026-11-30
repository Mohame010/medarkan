import 'package:equatable/equatable.dart';

class ConsultantEntitlements extends Equatable {
  const ConsultantEntitlements({
    required this.canPropose,
    required this.verificationState,
    required this.freeLimit,
    required this.freeRemaining,
    required this.freeResetsAt,
    required this.subscriptionRemaining,
  });
  final bool canPropose;
  final String verificationState;
  final int freeLimit;
  final int freeRemaining;
  final DateTime? freeResetsAt;
  final int subscriptionRemaining;
  bool get isVerified => verificationState == 'verified';
  @override
  List<Object?> get props => [
    canPropose,
    verificationState,
    freeLimit,
    freeRemaining,
    freeResetsAt,
    subscriptionRemaining,
  ];
}

class LegalRequestSummary extends Equatable {
  const LegalRequestSummary({
    required this.id,
    required this.category,
    required this.urgency,
    required this.governorateId,
    required this.title,
    required this.description,
    required this.attachmentCount,
    required this.isDirect,
    required this.publishedAtRaw,
    required this.expiresAt,
    this.status,
    this.pharmacyName,
  });
  final String id;
  final String category;
  final String urgency;
  final int governorateId;
  final String title;
  final String? description;
  final int? attachmentCount;
  final bool isDirect;
  final String publishedAtRaw;
  final DateTime expiresAt;
  final String? status;
  final String? pharmacyName;
  DateTime get publishedAt => DateTime.parse(publishedAtRaw);
  bool get isUrgent => urgency == 'urgent';
  bool get isGated => description == null;
  @override
  List<Object?> get props => [
    id,
    category,
    urgency,
    governorateId,
    title,
    description,
    attachmentCount,
    isDirect,
    publishedAtRaw,
    expiresAt,
    status,
    pharmacyName,
  ];
}

class LegalProposal extends Equatable {
  const LegalProposal({
    required this.id,
    required this.requestId,
    required this.requestTitle,
    required this.status,
    required this.message,
    required this.quotaSource,
    required this.ratePiasters,
    required this.createdAtRaw,
  });
  final String id;
  final String requestId;
  final String requestTitle;
  final String status;
  final String message;
  final String quotaSource;
  final int ratePiasters;
  final String createdAtRaw;
  @override
  List<Object?> get props => [
    id,
    requestId,
    requestTitle,
    status,
    message,
    quotaSource,
    ratePiasters,
    createdAtRaw,
  ];
}

class LegalMatch extends Equatable {
  const LegalMatch({
    required this.requestId,
    required this.category,
    required this.urgency,
    required this.title,
    required this.description,
    required this.governorateId,
    required this.attachmentCount,
    required this.status,
    required this.pharmacyName,
    required this.counterpartPhone,
  });
  final String requestId;
  final String category;
  final String urgency;
  final String title;
  final String description;
  final int governorateId;
  final int attachmentCount;
  final String status;
  final String? pharmacyName;
  final String counterpartPhone;
  @override
  List<Object?> get props => [
    requestId,
    category,
    urgency,
    title,
    description,
    governorateId,
    attachmentCount,
    status,
    pharmacyName,
    counterpartPhone,
  ];
}

class ConsultantReview extends Equatable {
  const ConsultantReview({
    required this.requestId,
    required this.stars,
    required this.comment,
    required this.status,
    required this.reviewerFirstName,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.createdAtRaw,
  });
  final String requestId;
  final int stars;
  final String comment;
  final String status;
  final String reviewerFirstName;
  final String governorateNameAr;
  final String governorateNameEn;
  final String createdAtRaw;
  @override
  List<Object?> get props => [
    requestId,
    stars,
    comment,
    status,
    reviewerFirstName,
    governorateNameAr,
    governorateNameEn,
    createdAtRaw,
  ];
}

class ConsultantOwnProfile extends Equatable {
  const ConsultantOwnProfile({
    required this.fullName,
    required this.barNumber,
    required this.barBranchId,
    required this.barGrade,
    required this.firstRegistrationYear,
    required this.bio,
    required this.hourlyRatePiasters,
    required this.ratingAverage,
    required this.ratingCount,
    required this.specialties,
  });
  final String fullName;
  final String barNumber;
  final int barBranchId;
  final String barGrade;
  final int firstRegistrationYear;
  final String bio;
  final int hourlyRatePiasters;
  final double ratingAverage;
  final int ratingCount;
  final List<String> specialties;
  @override
  List<Object?> get props => [
    fullName,
    barNumber,
    barBranchId,
    barGrade,
    firstRegistrationYear,
    bio,
    hourlyRatePiasters,
    ratingAverage,
    ratingCount,
    specialties,
  ];
}

class ConsultantPlan extends Equatable {
  const ConsultantPlan({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.proposals,
    required this.durationDays,
  });
  final String code;
  final String nameAr;
  final String nameEn;
  final int proposals;
  final int durationDays;
  @override
  List<Object?> get props => [code, nameAr, nameEn, proposals, durationDays];
}

class LegalRequestFilters extends Equatable {
  const LegalRequestFilters({
    this.category,
    this.governorateId,
    this.urgency,
    this.query,
  });
  final String? category;
  final int? governorateId;
  final String? urgency;
  final String? query;
  @override
  List<Object?> get props => [category, governorateId, urgency, query];
}
