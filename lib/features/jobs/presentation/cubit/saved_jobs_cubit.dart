import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/usecases/saved_jobs_use_case.dart';

enum SavedJobsStatus { initial, loading, loaded, failure }

class SavedJobsState extends Equatable {
  const SavedJobsState({
    this.status = SavedJobsStatus.initial,
    this.jobs = const {},
    this.actingJobId,
    this.errorCode,
    this.lastChangedJobId,
    this.lastChangeSaved,
    this.applicationsByJob = const {},
    this.applicationErrorCode,
  });

  final SavedJobsStatus status;
  final Map<String, SeekerJob> jobs;
  final String? actingJobId;
  final String? errorCode;
  final String? lastChangedJobId;
  final bool? lastChangeSaved;
  final Map<String, MyApplication> applicationsByJob;
  final String? applicationErrorCode;

  bool contains(String jobId) => jobs.containsKey(jobId);

  SavedJobsState copyWith({
    SavedJobsStatus? status,
    Map<String, SeekerJob>? jobs,
    String? Function()? actingJobId,
    String? Function()? errorCode,
    String? Function()? lastChangedJobId,
    bool? Function()? lastChangeSaved,
    Map<String, MyApplication>? applicationsByJob,
    String? Function()? applicationErrorCode,
  }) => SavedJobsState(
    status: status ?? this.status,
    jobs: jobs ?? this.jobs,
    actingJobId: actingJobId == null ? this.actingJobId : actingJobId(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    lastChangedJobId: lastChangedJobId == null
        ? this.lastChangedJobId
        : lastChangedJobId(),
    lastChangeSaved: lastChangeSaved == null
        ? this.lastChangeSaved
        : lastChangeSaved(),
    applicationsByJob: applicationsByJob ?? this.applicationsByJob,
    applicationErrorCode: applicationErrorCode == null
        ? this.applicationErrorCode
        : applicationErrorCode(),
  );

  @override
  List<Object?> get props => [
    status,
    jobs,
    actingJobId,
    errorCode,
    lastChangedJobId,
    lastChangeSaved,
    applicationsByJob,
    applicationErrorCode,
  ];
}

class SavedJobsCubit extends Cubit<SavedJobsState> {
  SavedJobsCubit({
    required SavedJobsUseCase savedJobs,
    required ApplicationsUseCase applications,
  }) : _applications = applications,
       _savedJobs = savedJobs,
       super(const SavedJobsState());

  final SavedJobsUseCase _savedJobs;
  final ApplicationsUseCase _applications;

  Future<void> load({bool includeApplicationStates = true}) async {
    emit(
      state.copyWith(
        status: SavedJobsStatus.loading,
        errorCode: () => null,
        lastChangedJobId: () => null,
        lastChangeSaved: () => null,
      ),
    );
    final result = await _savedJobs.getAll();
    if (isClosed) return;
    await result.when(
      success: (items) async {
        final applicationResult = includeApplicationStates
            ? await _applications.mineForJobs(
                items.map((job) => job.id).toList(growable: false),
              )
            : const ApiResult<Map<String, MyApplication>>.success({});
        if (isClosed) return;
        emit(
          state.copyWith(
            status: SavedJobsStatus.loaded,
            jobs: {for (final job in items) job.id: job},
            errorCode: () => null,
            applicationsByJob: applicationResult.dataOrNull ?? const {},
            applicationErrorCode: () => applicationResult.failureOrNull?.code,
          ),
        );
      },
      failure: (failure) async => emit(
        state.copyWith(
          status: SavedJobsStatus.failure,
          errorCode: () => failure.code ?? 'saved_jobs_error',
        ),
      ),
    );
  }

  Future<void> toggle(SeekerJob job) async {
    if (state.actingJobId != null) return;
    final wasSaved = state.contains(job.id);
    emit(
      state.copyWith(
        actingJobId: () => job.id,
        errorCode: () => null,
        lastChangedJobId: () => null,
        lastChangeSaved: () => null,
      ),
    );
    final result = wasSaved
        ? await _savedJobs.remove(job.id)
        : await _savedJobs.save(job);
    if (isClosed) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          actingJobId: () => null,
          errorCode: () => failure.code ?? 'saved_jobs_error',
        ),
      );
      return;
    }
    final updated = Map<String, SeekerJob>.of(state.jobs);
    if (wasSaved) {
      updated.remove(job.id);
    } else {
      updated[job.id] = job;
    }
    emit(
      state.copyWith(
        status: SavedJobsStatus.loaded,
        jobs: updated,
        actingJobId: () => null,
        lastChangedJobId: () => job.id,
        lastChangeSaved: () => !wasSaved,
      ),
    );
  }
}
