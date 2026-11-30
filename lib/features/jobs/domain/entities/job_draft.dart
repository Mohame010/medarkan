import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

class JobDraft extends Equatable {
  const JobDraft({
    required this.pharmacyId,
    required this.title,
    required this.description,
    required this.targetRole,
    required this.employmentType,
    required this.area,
    this.centerCode = '',
    this.areaCode = '',
    this.streetOrNeighborhood = '',
    this.questions = const [],
    required this.salaryMinPiasters,
    required this.salaryMaxPiasters,
    required this.salaryPeriod,
    required this.housingProvided,
    required this.transportAllowance,
  });

  final String pharmacyId;
  final String title;
  final String description;
  final String targetRole;
  final String employmentType;
  final String? area;
  final String centerCode;
  final String areaCode;
  final String streetOrNeighborhood;
  final List<JobQuestion> questions;
  final int? salaryMinPiasters;
  final int? salaryMaxPiasters;
  final String? salaryPeriod;
  final bool housingProvided;
  final bool transportAllowance;

  @override
  List<Object?> get props => [
    pharmacyId,
    title,
    description,
    targetRole,
    employmentType,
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
  ];
}
