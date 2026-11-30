import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_inbox_use_case.dart';

class UnreadNotificationsCubit extends Cubit<int> {
  UnreadNotificationsCubit({required NotificationInboxUseCase inbox})
    : _inbox = inbox,
      super(0);

  final NotificationInboxUseCase _inbox;

  Future<void> refresh() async {
    final result = await _inbox.unreadCount();
    if (!isClosed && result.isSuccess) emit(result.dataOrNull ?? 0);
  }
}
