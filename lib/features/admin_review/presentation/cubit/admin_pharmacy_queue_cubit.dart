import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_pharmacy_queue_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_state.dart';

class AdminPharmacyQueueCubit extends Cubit<AdminPharmacyQueueState> {
  AdminPharmacyQueueCubit({required ListAdminPharmacyQueueUseCase listQueue})
    : _listQueue = listQueue,
      super(const AdminPharmacyQueueState());

  static const pageSize = 20;
  final ListAdminPharmacyQueueUseCase _listQueue;
  Future<void>? _loadMoreFuture;

  Future<void> loadIfNeeded() async {
    if (state.phase != AdminPharmacyQueuePhase.initial) return;
    await load();
  }

  Future<void> load() => _loadFirstPage(refreshing: false);
  Future<void> refresh() => _loadFirstPage(refreshing: true);

  Future<AdminPharmacyQueueItem?> findItem(String requestId) async {
    await loadIfNeeded();
    var item = state.itemById(requestId);
    while (item == null && state.hasMore && state.errorCode == null) {
      final previousCount = state.items.length;
      await loadMore();
      item = state.itemById(requestId);
      if (state.items.length == previousCount) break;
    }
    return item;
  }

  Future<void> loadMore() {
    final active = _loadMoreFuture;
    if (active != null) return active;
    if (state.phase != AdminPharmacyQueuePhase.loaded ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isRefreshing ||
        state.items.isEmpty) {
      return Future.value();
    }
    late final Future<void> tracked;
    tracked = _performLoadMore().whenComplete(() {
      if (identical(_loadMoreFuture, tracked)) _loadMoreFuture = null;
    });
    _loadMoreFuture = tracked;
    return tracked;
  }

  Future<void> _performLoadMore() async {
    emit(state.copyWith(isLoadingMore: true, errorCode: () => null));
    final last = state.items.last;
    final result = await _listQueue(
      limit: pageSize,
      afterSubmittedAt: last.submittedAt,
      afterId: last.requestId,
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
    emit(
      state.copyWith(
        items: [
          ...state.items,
          ...page.where((item) => known.add(item.requestId)),
        ],
        hasMore: page.length == pageSize,
        isLoadingMore: false,
        errorCode: () => null,
      ),
    );
  }

  Future<void> _loadFirstPage({required bool refreshing}) async {
    if (refreshing) {
      if (state.isRefreshing) return;
      emit(state.copyWith(isRefreshing: true, errorCode: () => null));
    } else {
      if (state.phase == AdminPharmacyQueuePhase.loading) return;
      emit(
        const AdminPharmacyQueueState(phase: AdminPharmacyQueuePhase.loading),
      );
    }
    final result = await _listQueue(limit: pageSize);
    if (isClosed) return;
    final page = result.dataOrNull;
    if (page == null) {
      emit(
        AdminPharmacyQueueState(
          phase: state.items.isEmpty
              ? AdminPharmacyQueuePhase.error
              : AdminPharmacyQueuePhase.loaded,
          items: state.items,
          hasMore: state.hasMore,
          errorCode: result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    emit(
      AdminPharmacyQueueState(
        phase: AdminPharmacyQueuePhase.loaded,
        items: page,
        hasMore: page.length == pageSize,
      ),
    );
  }
}
