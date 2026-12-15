import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/jobs/domain/usecases/get_seeker_job_details_use_case.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/jobs/domain/usecases/saved_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_state.dart';

class SeekerJobDetailsCubit extends Cubit<SeekerJobDetailsState> {
  SeekerJobDetailsCubit({
    required this.jobId,
    required GetSeekerJobDetailsUseCase getDetails,
    required ApplicationsUseCase applications,
    required SavedJobsUseCase savedJobs,
    this.distanceKm,
  }) : _getDetails = getDetails,
       _applications = applications,
       _savedJobs = savedJobs,
       super(const SeekerJobDetailsState());

  final String jobId;
  final double? distanceKm;
  final GetSeekerJobDetailsUseCase _getDetails;
  final ApplicationsUseCase _applications;
  final SavedJobsUseCase _savedJobs;

  Future<void> load() async {
    final cachedResult = await _savedJobs.get(jobId);
    if (isClosed) return;

    final cachedJob = cachedResult.dataOrNull;
    if (cachedJob != null) {
      emit(
        SeekerJobDetailsState(
          status: SeekerJobDetailsStatus.loaded,
          job: cachedJob.withDistance(distanceKm),
        ),
      );
    } else {
      emit(const SeekerJobDetailsState(status: SeekerJobDetailsStatus.loading));
    }

    final result = await _getDetails(jobId);
    if (isClosed) return;
    await result.when(
      success: (job) async {
        final entitlementsFuture = _applications.entitlements();
        final applicationFuture = _applications.mineForJobs([jobId]);
        final entitlementsResult = await entitlementsFuture;
        final applicationResult = await applicationFuture;
        if (isClosed) return;
        entitlementsResult.when(
          success: (entitlements) => emit(
            SeekerJobDetailsState(
              status: SeekerJobDetailsStatus.loaded,
              job: job.withDistance(distanceKm),
              entitlements: entitlements,
              application: applicationResult.dataOrNull?[jobId],
              applicationLookupErrorCode: applicationResult.failureOrNull?.code,
            ),
          ),
          failure: (failure) => emit(
            SeekerJobDetailsState(
              status: SeekerJobDetailsStatus.loaded,
              job: job.withDistance(distanceKm),
              entitlementsErrorCode: failure.code ?? 'unknown',
              application: applicationResult.dataOrNull?[jobId],
              applicationLookupErrorCode: applicationResult.failureOrNull?.code,
            ),
          ),
        );
      },
      failure: (failure) {
        if (state.job != null) return;
        final code = failure is NetworkFailure
            ? 'offline'
            : failure.code ?? 'unknown';
        emit(
          SeekerJobDetailsState(
            status: code == 'job_not_found'
                ? SeekerJobDetailsStatus.notFound
                : code == 'offline'
                ? SeekerJobDetailsStatus.offline
                : SeekerJobDetailsStatus.failure,
            errorCode: code,
          ),
        );
      },
    );
  }

  Future<void> apply({
    String? contactPhone,
    String? cvUrl,
    List<JobQuestionAnswer> answers = const [],
  }) async {
    if (state.isApplying || state.application != null) return;
    emit(
      state.copyWith(
        isApplying: true,
        actionErrorCode: () => null,
        applicationSubmitted: false,
      ),
    );
    final result = await _applications.apply(
      jobId: jobId,
      consentShare: true,
      contactPhone: contactPhone,
      cvUrl: cvUrl,
      answers: answers,
    );
    if (isClosed) return;
    await result.when(
      success: (applicationId) async {
        final refreshed = await _applications.entitlements();
        final applicationResult = await _applications.mineForJobs([jobId]);
        if (isClosed) return;
        final now = DateTime.now().toUtc();
        emit(
          state.copyWith(
            isApplying: false,
            applicationSubmitted: true,
            application: () =>
                applicationResult.dataOrNull?[jobId] ??
                _submittedApplication(applicationId, now),
            applicationLookupErrorCode: () =>
                applicationResult.failureOrNull?.code,
            entitlements: refreshed.dataOrNull,
            entitlementsErrorCode: () => refreshed.failureOrNull?.code,
          ),
        );
      },
      failure: (failure) async => emit(
        state.copyWith(
          isApplying: false,
          actionErrorCode: () => failure.code ?? 'unknown',
        ),
      ),
    );
  }

  MyApplication? _submittedApplication(String applicationId, DateTime now) {
    final job = state.job;
    if (job == null) return null;
    return MyApplication(
      id: applicationId,
      jobId: job.id,
      status: ApplicationStatuses.submitted,
      jobTitle: job.title,
      pharmacyName: job.pharmacyName,
      governorateNameAr: job.governorateNameAr,
      governorateNameEn: job.governorateNameEn,
      createdAtRaw: now.toIso8601String(),
      createdAt: now,
      statusChangedAt: now,
      isJobAvailable: true,
    );
  }

  Future<void> withdraw() async {
    final application = state.application;
    if (application == null ||
        !application.canWithdraw ||
        state.isWithdrawing) {
      return;
    }
    emit(
      state.copyWith(
        isWithdrawing: true,
        actionErrorCode: () => null,
        applicationSubmitted: false,
        applicationWithdrawn: false,
      ),
    );
    final result = await _applications.withdraw(application.id);
    if (isClosed) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          isWithdrawing: false,
          actionErrorCode: () => failure.code ?? 'unknown',
        ),
      );
      return;
    }
    final refreshed = await _applications.mineForJobs([jobId]);
    if (isClosed) return;
    emit(
      state.copyWith(
        isWithdrawing: false,
        applicationWithdrawn: true,
        application: () =>
            refreshed.dataOrNull?[jobId] ??
            application.withStatus(
              ApplicationStatuses.withdrawn,
              DateTime.now().toUtc(),
            ),
        applicationLookupErrorCode: () => refreshed.failureOrNull?.code,
      ),
    );
  }
}
