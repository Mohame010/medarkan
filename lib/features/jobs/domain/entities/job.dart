import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

enum JobDisplayStatus { open, closed, expired }

class Job extends Equatable {
  const Job({
    required this.id,
    required this.pharmacyId,
    required this.pharmacyName,
    required this.pharmacyVerified,
    required this.pharmacyLocationSet,
    required this.title,
    required this.description,
    required this.targetRole,
    required this.employmentType,
    required this.governorateId,
    required this.area,
    this.centerCode,
    this.areaCode,
    this.streetOrNeighborhood,
    this.questions = const [],
    required this.salaryMinPiasters,
    required this.salaryMaxPiasters,
    required this.salaryPeriod,
    required this.housingProvided,
    required this.transportAllowance,
    required this.status,
    required this.expiresAt,
    required this.createdAtRaw,
    required this.updatedAt,
  });

  final String id;
  final String pharmacyId;
  final String pharmacyName;
  final bool pharmacyVerified;
  final bool pharmacyLocationSet;
  final String title;
  final String description;
  final String targetRole;
  final String employmentType;
  final int governorateId;
  final String? area;
  final String? centerCode;
  final String? areaCode;
  final String? streetOrNeighborhood;
  final List<JobQuestion> questions;
  final int? salaryMinPiasters;
  final int? salaryMaxPiasters;
  final String? salaryPeriod;
  final bool housingProvided;
  final bool transportAllowance;
  final String status;
  final DateTime expiresAt;

  /// Kept byte-for-byte as returned by PostgREST for keyset pagination.
  final String createdAtRaw;
  final DateTime updatedAt;

  DateTime? get createdAt => DateTime.tryParse(createdAtRaw);

  JobDisplayStatus displayStatus(DateTime now) {
    if (status == 'closed') return JobDisplayStatus.closed;
    return !expiresAt.isAfter(now)
        ? JobDisplayStatus.expired
        : JobDisplayStatus.open;
  }

  bool canEdit(DateTime now) => displayStatus(now) == JobDisplayStatus.open;
  bool canReopen(DateTime now) => displayStatus(now) != JobDisplayStatus.open;

  bool isVisibleToSeekers(DateTime now) =>
      displayStatus(now) == JobDisplayStatus.open &&
      pharmacyVerified &&
      pharmacyLocationSet;

  @override
  List<Object?> get props => [
    id,
    pharmacyId,
    pharmacyName,
    pharmacyVerified,
    pharmacyLocationSet,
    title,
    description,
    targetRole,
    employmentType,
    governorateId,
    area,
    centerCode,
    areaCode,
    streetOrNeighborhood,
    questions,
    salaryMinPiasters,
    salaryMaxPiasters,
    salaryPeriod,
    housingProvided,
    transportAllowance,
    status,
    expiresAt,
    createdAtRaw,
    updatedAt,
  ];
}
