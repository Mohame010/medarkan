import 'package:equatable/equatable.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';

enum SeekerJobSearchStatus {
  initial,
  loading,
  refreshing,
  loaded,
  loadingMore,
  empty,
  offline,
  failure,
}

enum SeekerLocationStatus {
  idle,
  rationale,
  locating,
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  lowAccuracy,
  timedOut,
  failed,
}

class SeekerJobSearchState extends Equatable {
  const SeekerJobSearchState({
    this.status = SeekerJobSearchStatus.initial,
    this.locationStatus = SeekerLocationStatus.idle,
    this.items = const [],
    this.governorates = const [],
    this.filters = const JobSearchFilters(),
    this.roles = const [],
    this.nextCursor,
    this.errorCode,
    this.applicationsByJob = const {},
    this.applicationStatusErrorCode,
  });

  final SeekerJobSearchStatus status;
  final SeekerLocationStatus locationStatus;
  final List<SeekerJob> items;
  final List<Governorate> governorates;
  final JobSearchFilters filters;
  final List<String> roles;
  final SeekerJobCursor? nextCursor;
  final String? errorCode;
  final Map<String, MyApplication> applicationsByJob;
  final String? applicationStatusErrorCode;

  bool get isPharmacist => roles.contains('pharmacist');
  bool get isIntern => roles.contains('intern');

  bool get hasMore => nextCursor != null;
  bool get isBusy =>
      status == SeekerJobSearchStatus.loading ||
      status == SeekerJobSearchStatus.refreshing;

  SeekerJobSearchState copyWith({
    SeekerJobSearchStatus? status,
    SeekerLocationStatus? locationStatus,
    List<SeekerJob>? items,
    List<Governorate>? governorates,
    JobSearchFilters? filters,
    List<String>? roles,
    SeekerJobCursor? Function()? nextCursor,
    String? Function()? errorCode,
    Map<String, MyApplication>? applicationsByJob,
    String? Function()? applicationStatusErrorCode,
  }) => SeekerJobSearchState(
    status: status ?? this.status,
    locationStatus: locationStatus ?? this.locationStatus,
    items: items ?? this.items,
    governorates: governorates ?? this.governorates,
    filters: filters ?? this.filters,
    roles: roles ?? this.roles,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    applicationsByJob: applicationsByJob ?? this.applicationsByJob,
    applicationStatusErrorCode: applicationStatusErrorCode == null
        ? this.applicationStatusErrorCode
        : applicationStatusErrorCode(),
  );

  @override
  List<Object?> get props => [
    status,
    locationStatus,
    items,
    governorates,
    filters,
    roles,
    nextCursor,
    errorCode,
    applicationsByJob,
    applicationStatusErrorCode,
  ];
}
