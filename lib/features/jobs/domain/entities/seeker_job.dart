import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

class SeekerJob extends Equatable {
  const SeekerJob({
    required this.id,
    required this.title,
    required this.description,
    required this.targetRole,
    required this.employmentType,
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
    required this.governorateId,
    required this.governorateNameAr,
    required this.governorateNameEn,
    required this.pharmacyName,
    required this.createdAtRaw,
    required this.expiresAt,
    required this.distanceKm,
  });

  final String id;
  final String title;
  final String? description;
  final String targetRole;
  final String employmentType;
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
  final int governorateId;
  final String governorateNameAr;
  final String governorateNameEn;
  final String pharmacyName;
  final String createdAtRaw;
  final DateTime expiresAt;
  final double? distanceKm;

  DateTime? get createdAt => DateTime.tryParse(createdAtRaw);

  String governorateName(String languageCode) =>
      languageCode == 'ar' ? governorateNameAr : governorateNameEn;

  SeekerJob withDistance(double? value) => SeekerJob(
    id: id,
    title: title,
    description: description,
    targetRole: targetRole,
    employmentType: employmentType,
    area: area,
    centerCode: centerCode,
    areaCode: areaCode,
    streetOrNeighborhood: streetOrNeighborhood,
    questions: questions,
    salaryMinPiasters: salaryMinPiasters,
    salaryMaxPiasters: salaryMaxPiasters,
    salaryPeriod: salaryPeriod,
    housingProvided: housingProvided,
    transportAllowance: transportAllowance,
    governorateId: governorateId,
    governorateNameAr: governorateNameAr,
    governorateNameEn: governorateNameEn,
    pharmacyName: pharmacyName,
    createdAtRaw: createdAtRaw,
    expiresAt: expiresAt,
    distanceKm: value,
  );

  @override
  List<Object?> get props => [
    id,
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
    governorateId,
    governorateNameAr,
    governorateNameEn,
    pharmacyName,
    createdAtRaw,
    expiresAt,
    distanceKm,
  ];
}
