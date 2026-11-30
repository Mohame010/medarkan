import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';

class JobListCubit extends Cubit<JobListState> {
  JobListCubit({
    required OwnerJobsUseCase jobs,
    required ListMyPharmaciesUseCase pharmacies,
    DateTime Function()? now,
  }) : _jobs = jobs,
       _pharmacies = pharmacies,
       _now = now ?? DateTime.now,
       super(const JobListState());

  final OwnerJobsUseCase _jobs;
  final ListMyPharmaciesUseCase _pharmacies;
  final DateTime Function() _now;

  Future<void> load({bool refresh = false}) async {
    emit(state.copyWith(status: JobListStatus.loading, errorCode: () => null));
    final pharmaciesResult = await _pharmacies();
    if (isClosed) return;
    if (pharmaciesResult.isFailure) {
      _emitFailure(pharmaciesResult.failureOrNull?.code);
      return;
    }
    final result = await _jobs.list(
      filter: state.filter,
      pharmacyId: state.pharmacyId,
      now: _now(),
    );
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: JobListStatus.loaded,
          items: page.items,
          pharmacies: pharmaciesResult.dataOrNull ?? const [],
          nextCursor: () => page.nextCursor,
          errorCode: () => null,
        ),
      ),
      failure: (failure) => _emitFailure(failure.code),
    );
  }

  Future<void> setFilter(JobListFilter filter) async {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    await load();
  }

  Future<void> setPharmacy(String? pharmacyId) async {
    if (pharmacyId == state.pharmacyId) return;
    emit(state.copyWith(pharmacyId: () => pharmacyId));
    await load();
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.status == JobListStatus.loadingMore) return;
    emit(state.copyWith(status: JobListStatus.loadingMore));
    final result = await _jobs.list(
      filter: state.filter,
      pharmacyId: state.pharmacyId,
      after: cursor,
      now: _now(),
    );
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: JobListStatus.loaded,
          items: [...state.items, ...page.items],
          nextCursor: () => page.nextCursor,
        ),
      ),
      failure: (failure) => _emitFailure(failure.code, keepItems: true),
    );
  }

  void _emitFailure(String? code, {bool keepItems = false}) {
    emit(
      state.copyWith(
        status: code == 'offline'
            ? JobListStatus.offline
            : JobListStatus.failure,
        items: keepItems ? state.items : const [],
        errorCode: () => code ?? 'unknown',
      ),
    );
  }
}
