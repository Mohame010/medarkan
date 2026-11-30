import 'package:equatable/equatable.dart';

class JobSearchFilters extends Equatable {
  const JobSearchFilters({
    this.governorateId,
    this.targetRole,
    this.employmentType,
    this.housing,
    this.transport,
    this.radiusKm,
  });

  final int? governorateId;
  final String? targetRole;
  final String? employmentType;
  final bool? housing;
  final bool? transport;
  final int? radiusKm;

  bool get isEmpty =>
      governorateId == null &&
      targetRole == null &&
      employmentType == null &&
      housing == null &&
      transport == null &&
      radiusKm == null;

  int get activeCount => [
    governorateId,
    targetRole,
    employmentType,
    housing,
    transport,
    radiusKm,
  ].where((value) => value != null).length;

  JobSearchFilters copyWith({
    int? Function()? governorateId,
    String? Function()? targetRole,
    String? Function()? employmentType,
    bool? Function()? housing,
    bool? Function()? transport,
    int? Function()? radiusKm,
  }) => JobSearchFilters(
    governorateId: governorateId == null
        ? this.governorateId
        : governorateId(),
    targetRole: targetRole == null ? this.targetRole : targetRole(),
    employmentType: employmentType == null
        ? this.employmentType
        : employmentType(),
    housing: housing == null ? this.housing : housing(),
    transport: transport == null ? this.transport : transport(),
    radiusKm: radiusKm == null ? this.radiusKm : radiusKm(),
  );

  @override
  List<Object?> get props => [
    governorateId,
    targetRole,
    employmentType,
    housing,
    transport,
    radiusKm,
  ];
}
