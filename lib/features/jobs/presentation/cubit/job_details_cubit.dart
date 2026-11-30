import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_state.dart';

class JobDetailsCubit extends Cubit<JobDetailsState> {
  JobDetailsCubit({required this.jobId, required OwnerJobsUseCase jobs})
    : _jobs = jobs,
      super(const JobDetailsState());

  final String jobId;
  final OwnerJobsUseCase _jobs;

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(state.copyWith(status: JobDetailsStatus.loading));
    final result = await _jobs.get(jobId);
    if (isClosed) return;
    if (result.isSuccess && result.dataOrNull != null) {
      emit(
        state.copyWith(
          status: JobDetailsStatus.loaded,
          job: () => result.dataOrNull,
          errorCode: () => null,
        ),
      );
    } else {
      _failure(result.failureOrNull?.code ?? 'job_not_found');
    }
  }

  Future<void> closeJob() => _act(() => _jobs.close(jobId), 'closed');
  Future<void> reopen(int durationDays) =>
      _act(() => _jobs.reopen(jobId, durationDays), 'reopened');

  Future<void> _act(
    Future<ApiResult<void>> Function() operation,
    String success,
  ) async {
    emit(
      state.copyWith(
        status: JobDetailsStatus.acting,
        actionSucceeded: () => null,
        errorCode: () => null,
      ),
    );
    final result = await operation();
    if (isClosed) return;
    if (result.isSuccess) {
      await load(quiet: true);
      if (isClosed) return;
      if (state.status == JobDetailsStatus.loaded) {
        emit(state.copyWith(actionSucceeded: () => success));
      }
      return;
    }
    final code = result.failureOrNull?.code ?? 'unknown';
    if (code == 'invalid_state') {
      final refreshed = await _jobs.get(jobId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: JobDetailsStatus.loaded,
          job: () => refreshed.dataOrNull ?? state.job,
          errorCode: () => 'invalid_state',
          invalidStateReloaded: true,
        ),
      );
      return;
    }
    _failure(code);
  }

  void _failure(String code) => emit(
    state.copyWith(
      status: code == 'offline'
          ? JobDetailsStatus.offline
          : JobDetailsStatus.failure,
      errorCode: () => code,
    ),
  );
}
