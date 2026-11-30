import 'package:equatable/equatable.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';

enum SeekerJobDetailsStatus {
  initial,
  loading,
  loaded,
  notFound,
  offline,
  failure,
}

class SeekerJobDetailsState extends Equatable {
  const SeekerJobDetailsState({
    this.status = SeekerJobDetailsStatus.initial,
    this.job,
    this.entitlements,
    this.errorCode,
    this.entitlementsErrorCode,
    this.actionErrorCode,
    this.applicationLookupErrorCode,
    this.isApplying = false,
    this.isWithdrawing = false,
    this.applicationSubmitted = false,
    this.applicationWithdrawn = false,
    this.application,
  });

  final SeekerJobDetailsStatus status;
  final SeekerJob? job;
  final ApplicationEntitlements? entitlements;
  final String? errorCode;
  final String? entitlementsErrorCode;
  final String? actionErrorCode;
  final String? applicationLookupErrorCode;
  final bool isApplying;
  final bool isWithdrawing;
  final bool applicationSubmitted;
  final bool applicationWithdrawn;
  final MyApplication? application;

  SeekerJobDetailsState copyWith({
    SeekerJobDetailsStatus? status,
    SeekerJob? job,
    ApplicationEntitlements? entitlements,
    String? Function()? errorCode,
    String? Function()? entitlementsErrorCode,
    String? Function()? actionErrorCode,
    String? Function()? applicationLookupErrorCode,
    bool? isApplying,
    bool? isWithdrawing,
    bool? applicationSubmitted,
    bool? applicationWithdrawn,
    MyApplication? Function()? application,
  }) => SeekerJobDetailsState(
    status: status ?? this.status,
    job: job ?? this.job,
    entitlements: entitlements ?? this.entitlements,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    entitlementsErrorCode: entitlementsErrorCode == null
        ? this.entitlementsErrorCode
        : entitlementsErrorCode(),
    actionErrorCode: actionErrorCode == null
        ? this.actionErrorCode
        : actionErrorCode(),
    applicationLookupErrorCode: applicationLookupErrorCode == null
        ? this.applicationLookupErrorCode
        : applicationLookupErrorCode(),
    isApplying: isApplying ?? this.isApplying,
    isWithdrawing: isWithdrawing ?? this.isWithdrawing,
    applicationSubmitted: applicationSubmitted ?? this.applicationSubmitted,
    applicationWithdrawn: applicationWithdrawn ?? this.applicationWithdrawn,
    application: application == null ? this.application : application(),
  );

  @override
  List<Object?> get props => [
    status,
    job,
    entitlements,
    errorCode,
    entitlementsErrorCode,
    actionErrorCode,
    applicationLookupErrorCode,
    isApplying,
    isWithdrawing,
    applicationSubmitted,
    applicationWithdrawn,
    application,
  ];
}
