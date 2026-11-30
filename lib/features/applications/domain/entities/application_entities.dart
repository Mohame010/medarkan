import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

abstract final class ApplicationStatuses {
  static const submitted = 'submitted';
  static const shortlisted = 'shortlisted';
  static const rejected = 'rejected';
  static const hired = 'hired';
  static const withdrawn = 'withdrawn';

  static const values = [submitted, shortlisted, rejected, hired, withdrawn];
  static const ownerTargets = [shortlisted, rejected, hired];
}

class ApplicationEntitlements extends Equatable {
  const ApplicationEntitlements({
    required this.canApply,
    required this.freeLimit,
    required this.freeWindowDays,
    required this.freeUsed,
    required this.freeRemaining,
    required this.subscriptionRemaining,
    required this.totalRemaining,
    this.credentialKind,
    this.freeResetsAt,
    this.subscriptionEndsAt,
  });

  final bool canApply;
  final String? credentialKind;
  final int freeLimit;
  final int freeWindowDays;
  final int freeUsed;
  final int freeRemaining;
  final int subscriptionRemaining;
  final DateTime? freeResetsAt;
  final DateTime? subscriptionEndsAt;
  final int totalRemaining;

  @override
  List<Object?> get props => [
    canApply,
    credentialKind,
    freeLimit,
    freeWindowDays,
    freeUsed,
    freeRemaining,
    subscriptionRemaining,
    freeResetsAt,
    subscriptionEndsAt,
    totalRemaining,
  ];
}

class ApplicationCursor extends Equatable {
  const ApplicationCursor({required this.createdAtRaw, required this.id});

  final String createdAtRaw;
  final String id;

  @override
  List<Object?> get props => [createdAtRaw, id];
}

class MyApplication extends Equatable {
  const MyApplication({
    required this.id,
    required this.jobId,
    required this.status,
    required this.jobTitle,
    required this.pharmacyName,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.createdAtRaw,
    required this.createdAt,
    required this.statusChangedAt,
    required this.isJobAvailable,
  });

  final String id;
  final String jobId;
  final String status;
  final String jobTitle;
  final String pharmacyName;
  final String governorateNameAr;
  final String governorateNameEn;
  final String createdAtRaw;
  final DateTime createdAt;
  final DateTime statusChangedAt;
  final bool isJobAvailable;

  bool get canWithdraw =>
      status == ApplicationStatuses.submitted ||
      status == ApplicationStatuses.shortlisted;

  MyApplication withStatus(String value, DateTime changedAt) => MyApplication(
    id: id,
    jobId: jobId,
    status: value,
    jobTitle: jobTitle,
    pharmacyName: pharmacyName,
    governorateNameAr: governorateNameAr,
    governorateNameEn: governorateNameEn,
    createdAtRaw: createdAtRaw,
    createdAt: createdAt,
    statusChangedAt: changedAt,
    isJobAvailable: isJobAvailable,
  );

  @override
  List<Object?> get props => [
    id,
    jobId,
    status,
    jobTitle,
    pharmacyName,
    governorateNameAr,
    governorateNameEn,
    createdAtRaw,
    createdAt,
    statusChangedAt,
    isJobAvailable,
  ];
}

class MyApplicationPage extends Equatable {
  const MyApplicationPage({required this.items, this.nextCursor});
  final List<MyApplication> items;
  final ApplicationCursor? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}

class OwnerApplication extends Equatable {
  const OwnerApplication({
    required this.id,
    this.jobId = '',
    this.jobTitle = '',
    required this.status,
    required this.createdAtRaw,
    required this.createdAt,
    required this.statusChangedAt,
    required this.applicantFullName,
    required this.applicantKind,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.contactPhone,
    this.universityNameAr,
    this.universityNameEn,
    this.graduationYear,
    this.answers = const [],
  });

  final String id;
  final String jobId;
  final String jobTitle;
  final String status;
  final String createdAtRaw;
  final DateTime createdAt;
  final DateTime statusChangedAt;
  final String applicantFullName;
  final String applicantKind;
  final String governorateNameAr;
  final String governorateNameEn;
  final String? universityNameAr;
  final String? universityNameEn;
  final int? graduationYear;
  final String contactPhone;
  final List<JobQuestionAnswer> answers;

  List<String> get allowedNextStatuses => switch (status) {
    ApplicationStatuses.submitted => const [
      ApplicationStatuses.shortlisted,
      ApplicationStatuses.hired,
      ApplicationStatuses.rejected,
    ],
    ApplicationStatuses.shortlisted => const [
      ApplicationStatuses.hired,
      ApplicationStatuses.rejected,
    ],
    _ => const [],
  };

  @override
  List<Object?> get props => [
    id,
    jobId,
    jobTitle,
    status,
    createdAtRaw,
    createdAt,
    statusChangedAt,
    applicantFullName,
    applicantKind,
    governorateNameAr,
    governorateNameEn,
    universityNameAr,
    universityNameEn,
    graduationYear,
    contactPhone,
    answers,
  ];
}

enum OwnerApplicationsSort { newest, oldest }

class OwnerApplicationPage extends Equatable {
  const OwnerApplicationPage({required this.items, this.nextCursor});
  final List<OwnerApplication> items;
  final ApplicationCursor? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}
