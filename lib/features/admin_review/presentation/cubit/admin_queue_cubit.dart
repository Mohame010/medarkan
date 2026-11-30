import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_queue_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_state.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class AdminQueueCubit extends Cubit<AdminQueueState> {
  AdminQueueCubit({
    required ListAdminQueueUseCase listQueue,
    this.kind = AdminReviewKind.practitioner,
  })
    : _listQueue = listQueue,
      super(const AdminQueueState());

  static const int pageSize = 20;
  final ListAdminQueueUseCase _listQueue;
  final AdminReviewKind kind;

  Future<void> load() => _loadPage(replace: true, refreshing: false);
  Future<void> refresh() => _loadPage(replace: true, refreshing: true);

  Future<void> loadMore() async {
    if (state.phase != AdminQueuePhase.loaded ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isRefreshing) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true, errorCode: () => null));
    final last = state.items.last;
    final result = await _listQueue(
      limit: pageSize,
      afterSubmittedAt: last.submittedAt,
      afterId: last.requestId,
      kind: kind,
    );
    if (isClosed) return;
    final page = result.dataOrNull;
    if (page == null) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    final known = state.items.map((item) => item.requestId).toSet();
    final additions = page.where((item) => known.add(item.requestId));
    emit(
      state.copyWith(
        items: [...state.items, ...additions],
        hasMore: page.length == pageSize,
        isLoadingMore: false,
        errorCode: () => null,
      ),
    );
  }

  Future<void> _loadPage({
    required bool replace,
    required bool refreshing,
  }) async {
    if (refreshing) {
      emit(state.copyWith(isRefreshing: true, errorCode: () => null));
    } else {
      emit(const AdminQueueState());
    }
    final result = await _listQueue(limit: pageSize, kind: kind);
    if (isClosed) return;
    final page = result.dataOrNull;
    if (page == null) {
      emit(
        AdminQueueState(
          phase: state.items.isEmpty
              ? AdminQueuePhase.error
              : AdminQueuePhase.loaded,
          items: state.items,
          hasMore: state.hasMore,
          errorCode: result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    emit(
      AdminQueueState(
        phase: AdminQueuePhase.loaded,
        items: page,
        hasMore: page.length == pageSize,
      ),
    );
  }
}
