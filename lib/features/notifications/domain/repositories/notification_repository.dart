import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

abstract interface class NotificationRepository {
  Future<ApiResult<void>> registerToken(String token);
  Future<ApiResult<void>> unregisterToken(String token);
  Future<ApiResult<NotificationPreferences>> getPreferences();
  Future<ApiResult<void>> updatePreferences(
    NotificationPreferences preferences,
  );
  Future<ApiResult<NotificationPage>> list({NotificationCursor? after});
  Future<ApiResult<int>> getUnreadCount();
  Future<ApiResult<void>> markRead(String notificationId);
  Future<ApiResult<int>> markAllRead();
}
