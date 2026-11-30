import 'package:equatable/equatable.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

enum JobFormStatus {
  initial,
  loading,
  ready,
  submitting,
  success,
  offline,
  failure,
}

class JobFormState extends Equatable {
  const JobFormState({
    this.status = JobFormStatus.initial,
    this.job,
    this.pharmacies = const [],
    this.centers = const [],
    this.createdJobId,
    this.errorCode,
    this.invalidStateReloaded = false,
  });

  final JobFormStatus status;
  final Job? job;
  final List<Pharmacy> pharmacies;
  final List<EgyptCenter> centers;
  final String? createdJobId;
  final String? errorCode;
  final bool invalidStateReloaded;

  bool get isEditing => job != null;

  JobFormState copyWith({
    JobFormStatus? status,
    Job? Function()? job,
    List<Pharmacy>? pharmacies,
    List<EgyptCenter>? centers,
    String? Function()? createdJobId,
    String? Function()? errorCode,
    bool? invalidStateReloaded,
  }) => JobFormState(
    status: status ?? this.status,
    job: job == null ? this.job : job(),
    pharmacies: pharmacies ?? this.pharmacies,
    centers: centers ?? this.centers,
    createdJobId: createdJobId == null ? this.createdJobId : createdJobId(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    invalidStateReloaded: invalidStateReloaded ?? this.invalidStateReloaded,
  );

  @override
  List<Object?> get props => [
    status,
    job,
    pharmacies,
    centers,
    createdJobId,
    errorCode,
    invalidStateReloaded,
  ];
}
