import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';

class OwnerApplicationsState extends Equatable {
  const OwnerApplicationsState({
    this.status = ApplicationsListStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.filter,
    this.errorCode,
    this.actionErrorCode,
    this.actingApplicationId,
    this.actionSucceeded = false,
  });

  final ApplicationsListStatus status;
  final List<OwnerApplication> items;
  final ApplicationCursor? nextCursor;
  final String? filter;
  final String? errorCode;
  final String? actionErrorCode;
  final String? actingApplicationId;
  final bool actionSucceeded;

  OwnerApplicationsState copyWith({
    ApplicationsListStatus? status,
    List<OwnerApplication>? items,
    ApplicationCursor? Function()? nextCursor,
    String? Function()? filter,
    String? Function()? errorCode,
    String? Function()? actionErrorCode,
    String? Function()? actingApplicationId,
    bool? actionSucceeded,
  }) => OwnerApplicationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    filter: filter == null ? this.filter : filter(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    actionErrorCode: actionErrorCode == null
        ? this.actionErrorCode
        : actionErrorCode(),
    actingApplicationId: actingApplicationId == null
        ? this.actingApplicationId
        : actingApplicationId(),
    actionSucceeded: actionSucceeded ?? this.actionSucceeded,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    nextCursor,
    filter,
    errorCode,
    actionErrorCode,
    actingApplicationId,
    actionSucceeded,
  ];
}

class OwnerApplicationsCubit extends Cubit<OwnerApplicationsState> {
  OwnerApplicationsCubit({
    required this.jobId,
    required ApplicationsUseCase applications,
  }) : _applications = applications,
       super(const OwnerApplicationsState());

  final String jobId;
  final ApplicationsUseCase _applications;

  Future<ApiResult<String?>> ownerCv(String applicationId) =>
      _applications.ownerCv(applicationId);

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ApplicationsListStatus.loading,
        errorCode: () => null,
        actionErrorCode: () => null,
        actionSucceeded: false,
      ),
    );
    final result = await _applications.listForJob(
      jobId: jobId,
      status: state.filter,
    );
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: ApplicationsListStatus.loaded,
          items: page.items,
          nextCursor: () => page.nextCursor,
          errorCode: () => null,
          actingApplicationId: () => null,
        ),
      ),
      failure: (failure) => _emitFailure(failure, keepItems: false),
    );
  }

  Future<void> setFilter(String? status) async {
    if (status == state.filter) return;
    emit(state.copyWith(filter: () => status));
    await load();
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.status == ApplicationsListStatus.loadingMore) {
      return;
    }
    emit(state.copyWith(status: ApplicationsListStatus.loadingMore));
    final result = await _applications.listForJob(
      jobId: jobId,
      status: state.filter,
      after: cursor,
    );
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: ApplicationsListStatus.loaded,
          items: [...state.items, ...page.items],
          nextCursor: () => page.nextCursor,
        ),
      ),
      failure: (failure) => _emitFailure(failure, keepItems: true),
    );
  }

  Future<void> setStatus(String applicationId, String status) async {
    if (state.actingApplicationId != null) return;
    emit(
      state.copyWith(
        actingApplicationId: () => applicationId,
        actionErrorCode: () => null,
        actionSucceeded: false,
      ),
    );
    final result = await _applications.setOwnerStatus(
      applicationId: applicationId,
      status: status,
    );
    if (isClosed) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      final code = failure.code ?? 'unknown';
      if (code == 'invalid_state') {
        await load();
        if (!isClosed) {
          emit(
            state.copyWith(actionErrorCode: () => code, actionSucceeded: false),
          );
        }
        return;
      }
      emit(
        state.copyWith(
          actingApplicationId: () => null,
          actionErrorCode: () => code,
        ),
      );
      return;
    }
    await load();
    if (!isClosed) emit(state.copyWith(actionSucceeded: true));
  }

  void _emitFailure(Failure failure, {required bool keepItems}) {
    emit(
      state.copyWith(
        status: failure is NetworkFailure
            ? ApplicationsListStatus.offline
            : ApplicationsListStatus.failure,
        items: keepItems ? state.items : const [],
        errorCode: () => failure.code ?? 'unknown',
        actingApplicationId: () => null,
      ),
    );
  }
}
