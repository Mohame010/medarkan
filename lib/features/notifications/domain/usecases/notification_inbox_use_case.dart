import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';

class NotificationInboxUseCase {
  const NotificationInboxUseCase(this._repository);

  final NotificationRepository _repository;

  Future<ApiResult<NotificationPage>> list({NotificationCursor? after}) =>
      _repository.list(after: after);
  Future<ApiResult<int>> unreadCount() => _repository.getUnreadCount();
  Future<ApiResult<void>> markRead(String id) => _repository.markRead(id);
  Future<ApiResult<int>> markAllRead() => _repository.markAllRead();
}
