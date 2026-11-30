import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';

enum ApplicationsListStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  offline,
  failure,
}

class MyApplicationsState extends Equatable {
  const MyApplicationsState({
    this.status = ApplicationsListStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.filter,
    this.entitlements,
    this.entitlementsLoading = false,
    this.entitlementsErrorCode,
    this.errorCode,
    this.actionErrorCode,
    this.actingApplicationId,
    this.actionSucceeded = false,
  });

  final ApplicationsListStatus status;
  final List<MyApplication> items;
  final ApplicationCursor? nextCursor;
  final String? filter;
  final ApplicationEntitlements? entitlements;
  final bool entitlementsLoading;
  final String? entitlementsErrorCode;
  final String? errorCode;
  final String? actionErrorCode;
  final String? actingApplicationId;
  final bool actionSucceeded;

  MyApplicationsState copyWith({
    ApplicationsListStatus? status,
    List<MyApplication>? items,
    ApplicationCursor? Function()? nextCursor,
    String? Function()? filter,
    ApplicationEntitlements? entitlements,
    bool? entitlementsLoading,
    String? Function()? entitlementsErrorCode,
    String? Function()? errorCode,
    String? Function()? actionErrorCode,
    String? Function()? actingApplicationId,
    bool? actionSucceeded,
  }) => MyApplicationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    filter: filter == null ? this.filter : filter(),
    entitlements: entitlements ?? this.entitlements,
    entitlementsLoading: entitlementsLoading ?? this.entitlementsLoading,
    entitlementsErrorCode: entitlementsErrorCode == null
        ? this.entitlementsErrorCode
        : entitlementsErrorCode(),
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
    entitlements,
    entitlementsLoading,
    entitlementsErrorCode,
    errorCode,
    actionErrorCode,
    actingApplicationId,
    actionSucceeded,
  ];
}

class MyApplicationsCubit extends Cubit<MyApplicationsState> {
  MyApplicationsCubit({required ApplicationsUseCase applications})
    : _applications = applications,
      super(const MyApplicationsState());

  final ApplicationsUseCase _applications;
  bool _loadingEntitlements = false;

  Future<void> refreshEntitlements() async {
    if (_loadingEntitlements) return;
    _loadingEntitlements = true;
    emit(
      state.copyWith(
        entitlementsLoading: true,
        entitlementsErrorCode: () => null,
      ),
    );
    try {
      final result = await _applications.entitlements();
      if (isClosed) return;
      emit(
        state.copyWith(
          entitlements: result.dataOrNull,
          entitlementsLoading: false,
          entitlementsErrorCode: () => result.failureOrNull?.code,
        ),
      );
    } finally {
      _loadingEntitlements = false;
    }
  }

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ApplicationsListStatus.loading,
        errorCode: () => null,
        actionErrorCode: () => null,
        actionSucceeded: false,
      ),
    );
    await refreshEntitlements();
    if (isClosed) return;
    final applicationsResult = await _applications.listMine(
      status: state.filter,
    );
    if (isClosed) return;
    applicationsResult.when(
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
    final result = await _applications.listMine(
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

  Future<void> withdraw(String applicationId) async {
    if (state.actingApplicationId != null) return;
    emit(
      state.copyWith(
        actingApplicationId: () => applicationId,
        actionErrorCode: () => null,
        actionSucceeded: false,
      ),
    );
    final result = await _applications.withdraw(applicationId);
    if (isClosed) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          actingApplicationId: () => null,
          actionErrorCode: () => failure.code ?? 'unknown',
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
