import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

const registerDeviceTokenRpc = 'register_device_token';
const unregisterDeviceTokenRpc = 'unregister_device_token';
const getNotificationPreferencesRpc = 'get_my_notification_preferences';
const updateNotificationPreferencesRpc = 'update_my_notification_preferences';
const listNotificationsRpc = 'list_my_notifications';
const getUnreadNotificationCountRpc = 'get_my_unread_notification_count';
const markNotificationReadRpc = 'mark_notification_read';
const markAllNotificationsReadRpc = 'mark_all_notifications_read';

Map<String, Object?> notificationListParameters(NotificationCursor? after) => {
  'p_limit': 20,
  'p_after_created_at': after?.createdAtRaw,
  'p_after_id': after?.id,
};

String notificationFailureCode(String message) =>
    const {
      'unauthorized',
      'invalid_platform',
      'invalid_token',
      'invalid_preferences',
      'invalid_filter',
      'notification_not_found',
    }.contains(message)
    ? message
    : 'unknown';
