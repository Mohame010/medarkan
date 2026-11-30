import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';

enum JobDetailsStatus { initial, loading, loaded, acting, offline, failure }

class JobDetailsState extends Equatable {
  const JobDetailsState({
    this.status = JobDetailsStatus.initial,
    this.job,
    this.errorCode,
    this.actionSucceeded,
    this.invalidStateReloaded = false,
  });

  final JobDetailsStatus status;
  final Job? job;
  final String? errorCode;
  final String? actionSucceeded;
  final bool invalidStateReloaded;

  JobDetailsState copyWith({
    JobDetailsStatus? status,
    Job? Function()? job,
    String? Function()? errorCode,
    String? Function()? actionSucceeded,
    bool? invalidStateReloaded,
  }) => JobDetailsState(
    status: status ?? this.status,
    job: job == null ? this.job : job(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    actionSucceeded: actionSucceeded == null
        ? this.actionSucceeded
        : actionSucceeded(),
    invalidStateReloaded: invalidStateReloaded ?? this.invalidStateReloaded,
  );

  @override
  List<Object?> get props => [
    status, job, errorCode, actionSucceeded, invalidStateReloaded,
  ];
}
