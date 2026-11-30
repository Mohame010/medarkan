import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_inbox_use_case.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_state.dart';

class NotificationInboxCubit extends Cubit<NotificationInboxState> {
  NotificationInboxCubit({required NotificationInboxUseCase inbox})
    : _inbox = inbox,
      super(const NotificationInboxState());

  final NotificationInboxUseCase _inbox;

  Future<void> load() async {
    emit(state.copyWith(status: NotificationInboxStatus.loading));
    final result = await _inbox.list();
    if (isClosed) return;
    if (result.isSuccess) {
      final page = result.dataOrNull!;
      emit(
        state.copyWith(
          status: NotificationInboxStatus.loaded,
          items: page.items,
          nextCursor: () => page.nextCursor,
          failureCode: () => null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: NotificationInboxStatus.error,
          failureCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
    }
  }

  Future<void> refresh() => load();

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.nextCursor == null) return;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _inbox.list(after: state.nextCursor);
    if (isClosed) return;
    if (result.isSuccess) {
      final page = result.dataOrNull!;
      final byId = {for (final item in state.items) item.id: item};
      for (final item in page.items) {
        byId[item.id] = item;
      }
      emit(
        state.copyWith(
          items: byId.values.toList(growable: false),
          nextCursor: () => page.nextCursor,
          isLoadingMore: false,
          failureCode: () => null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLoadingMore: false,
          failureCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
    }
  }

  Future<void> markRead(String id) async {
    final result = await _inbox.markRead(id);
    if (isClosed || result.isFailure) return;
    final now = DateTime.now().toUtc();
    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            if (item.id == id && !item.isRead)
              item.copyWith(readAt: () => now)
            else
              item,
        ],
      ),
    );
  }

  Future<void> markAllRead() async {
    final result = await _inbox.markAllRead();
    if (isClosed || result.isFailure) return;
    final now = DateTime.now().toUtc();
    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            if (item.isRead) item else item.copyWith(readAt: () => now),
        ],
      ),
    );
  }
}
