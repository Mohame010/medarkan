import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';

class OwnerApplicationsFeedState extends Equatable {
  const OwnerApplicationsFeedState({
    this.status = ApplicationsListStatus.initial,
    this.items = const [],
    this.sort = OwnerApplicationsSort.newest,
    this.nextCursor,
    this.errorCode,
  });

  final ApplicationsListStatus status;
  final List<OwnerApplication> items;
  final OwnerApplicationsSort sort;
  final ApplicationCursor? nextCursor;
  final String? errorCode;

  OwnerApplicationsFeedState copyWith({
    ApplicationsListStatus? status,
    List<OwnerApplication>? items,
    OwnerApplicationsSort? sort,
    ApplicationCursor? Function()? nextCursor,
    String? Function()? errorCode,
  }) => OwnerApplicationsFeedState(
    status: status ?? this.status,
    items: items ?? this.items,
    sort: sort ?? this.sort,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [status, items, sort, nextCursor, errorCode];
}

class OwnerApplicationsFeedCubit extends Cubit<OwnerApplicationsFeedState> {
  OwnerApplicationsFeedCubit(this._applications)
    : super(const OwnerApplicationsFeedState());

  final ApplicationsUseCase _applications;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ApplicationsListStatus.loading,
        errorCode: () => null,
      ),
    );
    final result = await _applications.listForOwner(sort: state.sort);
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: ApplicationsListStatus.loaded,
          items: page.items,
          nextCursor: () => page.nextCursor,
        ),
      ),
      failure: (failure) => _failure(failure, keepItems: false),
    );
  }

  Future<void> setSort(OwnerApplicationsSort sort) async {
    if (sort == state.sort) return;
    emit(OwnerApplicationsFeedState(sort: sort));
    await load();
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.status == ApplicationsListStatus.loadingMore) {
      return;
    }
    emit(state.copyWith(status: ApplicationsListStatus.loadingMore));
    final result = await _applications.listForOwner(
      sort: state.sort,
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
      failure: (failure) => _failure(failure, keepItems: true),
    );
  }

  void _failure(Failure failure, {required bool keepItems}) => emit(
    state.copyWith(
      status: failure is NetworkFailure
          ? ApplicationsListStatus.offline
          : ApplicationsListStatus.failure,
      items: keepItems ? state.items : const [],
      errorCode: () => failure.code ?? 'unknown',
    ),
  );
}
