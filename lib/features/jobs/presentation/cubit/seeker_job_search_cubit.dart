import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';
import 'package:medarkan/features/jobs/domain/usecases/search_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';

class SeekerJobSearchCubit extends Cubit<SeekerJobSearchState> {
  SeekerJobSearchCubit({
    required SearchJobsUseCase jobs,
    required GetMyRolesUseCase getRoles,
    required GetGovernoratesUseCase getGovernorates,
    required ApplicationsUseCase applications,
    Duration debounceDuration = const Duration(milliseconds: 350),
  }) : _jobs = jobs,
       _getRoles = getRoles,
       _getGovernorates = getGovernorates,
       _applications = applications,
       _debounceDuration = debounceDuration,
       super(const SeekerJobSearchState());

  final SearchJobsUseCase _jobs;
  final GetMyRolesUseCase _getRoles;
  final GetGovernoratesUseCase _getGovernorates;
  final ApplicationsUseCase _applications;
  final Duration _debounceDuration;
  Timer? _debounce;
  JobSearchFilters? _pendingLocationFilters;
  int _requestGeneration = 0;

  Future<void> load() async {
    emit(state.copyWith(status: SeekerJobSearchStatus.loading));
    final rolesResult = await _getRoles();
    if (isClosed) return;
    if (rolesResult.isFailure) {
      _emitFailure(rolesResult.failureOrNull);
      return;
    }
    final governoratesResult = await _getGovernorates();
    if (isClosed) return;
    if (governoratesResult.isFailure) {
      _emitFailure(governoratesResult.failureOrNull);
      return;
    }
    final roles = rolesResult.dataOrNull ?? const <String>[];
    final practitionerRoles = roles
        .where((role) => role == 'pharmacist' || role == 'intern')
        .toList(growable: false);
    final defaultRole = practitionerRoles.length == 1
        ? practitionerRoles.single
        : null;
    final filters = JobSearchFilters(targetRole: defaultRole);
    emit(
      state.copyWith(
        roles: roles,
        governorates: governoratesResult.dataOrNull ?? const [],
        filters: filters,
      ),
    );
    await _search(filters, clearItems: true);
  }

  JobSearchFilters _enforceRoleConstraint(JobSearchFilters filters) {
    if (state.roles.contains('pharmacist') && !state.roles.contains('intern')) {
      return filters.copyWith(targetRole: () => 'pharmacist');
    }
    if (state.roles.contains('intern') && !state.roles.contains('pharmacist')) {
      return filters.copyWith(targetRole: () => 'intern');
    }
    return filters;
  }

  void applyFilters(JobSearchFilters filters) {
    _debounce?.cancel();
    _requestGeneration++;
    final constrainedFilters = _enforceRoleConstraint(filters);
    if (constrainedFilters.radiusKm != null && !_jobs.hasSessionLocation) {
      _pendingLocationFilters = constrainedFilters;
      emit(state.copyWith(locationStatus: SeekerLocationStatus.rationale));
      return;
    }
    if (constrainedFilters.radiusKm == null) {
      unawaited(_jobs.clearLocation());
    }
    _schedule(constrainedFilters);
  }

  Future<void> captureLocation() async {
    emit(state.copyWith(locationStatus: SeekerLocationStatus.locating));
    final result = await _jobs.captureLocation();
    if (isClosed || result.status == AppLocationCaptureStatus.cancelled) return;
    if (result.status == AppLocationCaptureStatus.ready) {
      final filters = _pendingLocationFilters ?? state.filters;
      _pendingLocationFilters = null;
      emit(state.copyWith(locationStatus: SeekerLocationStatus.idle));
      await _search(filters, clearItems: false);
      return;
    }
    await _jobs.clearLocation();
    emit(state.copyWith(locationStatus: _locationStatus(result.status)));
  }

  void declineLocation() {
    final filters = (_pendingLocationFilters ?? state.filters).copyWith(
      radiusKm: () => null,
    );
    _pendingLocationFilters = null;
    unawaited(_jobs.clearLocation());
    emit(state.copyWith(locationStatus: SeekerLocationStatus.idle));
    _schedule(filters);
  }

  Future<void> openAppSettings() => _jobs.openAppSettings();

  Future<void> openLocationSettings() => _jobs.openLocationSettings();

  Future<void> refresh() => _search(state.filters, clearItems: false);

  Future<void> retry() =>
      _search(state.filters, clearItems: state.items.isEmpty);

  Future<void> clearFilters() async {
    _debounce?.cancel();
    _requestGeneration++;
    _pendingLocationFilters = null;
    await _jobs.clearLocation();
    if (isClosed) return;
    final defaultFilters = _enforceRoleConstraint(const JobSearchFilters());
    await _search(defaultFilters, clearItems: false);
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.status != SeekerJobSearchStatus.loaded) {
      return;
    }
    final generation = _requestGeneration;
    emit(state.copyWith(status: SeekerJobSearchStatus.loadingMore));
    final result = await _jobs.search(filters: state.filters, after: cursor);
    if (isClosed || generation != _requestGeneration) return;
    await result.when(
      success: (page) => _acceptPage(page, generation, append: true),
      failure: (failure) async => _emitFailure(failure, keepItems: true),
    );
  }

  double? distanceFor(String jobId) {
    for (final job in state.items) {
      if (job.id == jobId) return job.distanceKm;
    }
    return null;
  }

  Future<void> refreshApplicationStatuses() async {
    final ids = state.items.map((job) => job.id).toList(growable: false);
    final result = await _applications.mineForJobs(ids);
    if (isClosed) return;
    emit(
      state.copyWith(
        applicationsByJob: result.dataOrNull ?? state.applicationsByJob,
        applicationStatusErrorCode: () => result.failureOrNull?.code,
      ),
    );
  }

  void _schedule(JobSearchFilters filters) {
    _debounce = Timer(_debounceDuration, () {
      if (!isClosed) _search(filters, clearItems: false);
    });
  }

  Future<void> _search(
    JobSearchFilters filters, {
    required bool clearItems,
  }) async {
    final generation = ++_requestGeneration;
    emit(
      state.copyWith(
        status: clearItems || state.items.isEmpty
            ? SeekerJobSearchStatus.loading
            : SeekerJobSearchStatus.refreshing,
        filters: filters,
        items: clearItems ? const [] : state.items,
        nextCursor: () => null,
        errorCode: () => null,
      ),
    );
    final result = await _jobs.search(filters: filters);
    if (isClosed || generation != _requestGeneration) return;
    await result.when(
      success: (page) => _acceptPage(page, generation, append: false),
      failure: (failure) async => _emitFailure(failure, keepItems: !clearItems),
    );
  }

  Future<void> _acceptPage(
    SeekerJobPage page,
    int generation, {
    required bool append,
  }) async {
    final applicationResult = await _applications.mineForJobs(
      page.items.map((job) => job.id).toList(growable: false),
    );
    if (isClosed || generation != _requestGeneration) return;
    final itemsById = <String, SeekerJob>{
      if (append)
        for (final job in state.items) job.id: job,
      for (final job in page.items) job.id: job,
    };
    emit(
      state.copyWith(
        status: !append && page.items.isEmpty
            ? SeekerJobSearchStatus.empty
            : SeekerJobSearchStatus.loaded,
        items: itemsById.values.toList(growable: false),
        nextCursor: () => page.nextCursor,
        errorCode: () => null,
        applicationsByJob: {
          if (append) ...state.applicationsByJob,
          ...?applicationResult.dataOrNull,
        },
        applicationStatusErrorCode: () => applicationResult.failureOrNull?.code,
      ),
    );
  }

  void _emitFailure(Failure? failure, {bool keepItems = false}) {
    final code = failure is NetworkFailure
        ? 'offline'
        : failure?.code ?? 'unknown';
    emit(
      state.copyWith(
        status: code == 'offline'
            ? SeekerJobSearchStatus.offline
            : SeekerJobSearchStatus.failure,
        items: keepItems ? state.items : const [],
        errorCode: () => code,
      ),
    );
  }

  static SeekerLocationStatus _locationStatus(
    AppLocationCaptureStatus status,
  ) => switch (status) {
    AppLocationCaptureStatus.servicesDisabled =>
      SeekerLocationStatus.servicesDisabled,
    AppLocationCaptureStatus.permissionDenied =>
      SeekerLocationStatus.permissionDenied,
    AppLocationCaptureStatus.permissionDeniedForever =>
      SeekerLocationStatus.permissionDeniedForever,
    AppLocationCaptureStatus.lowAccuracy => SeekerLocationStatus.lowAccuracy,
    AppLocationCaptureStatus.timedOut => SeekerLocationStatus.timedOut,
    AppLocationCaptureStatus.failed => SeekerLocationStatus.failed,
    AppLocationCaptureStatus.ready ||
    AppLocationCaptureStatus.cancelled => SeekerLocationStatus.idle,
  };

  @override
  Future<void> close() async {
    _debounce?.cancel();
    _requestGeneration++;
    await _jobs.dispose();
    return super.close();
  }
}
