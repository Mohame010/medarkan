import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/notifications/data/models/notification_models.dart';
import 'package:medarkan/features/notifications/data/repositories/notification_repository_contract.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

void main() {
  test('uses the exact notification RPC names', () {
    expect(registerDeviceTokenRpc, 'register_device_token');
    expect(unregisterDeviceTokenRpc, 'unregister_device_token');
    expect(getNotificationPreferencesRpc, 'get_my_notification_preferences');
    expect(
      updateNotificationPreferencesRpc,
      'update_my_notification_preferences',
    );
    expect(listNotificationsRpc, 'list_my_notifications');
    expect(getUnreadNotificationCountRpc, 'get_my_unread_notification_count');
    expect(markNotificationReadRpc, 'mark_notification_read');
    expect(markAllNotificationsReadRpc, 'mark_all_notifications_read');
  });

  test('preserves the raw timestamp in keyset parameters', () {
    const cursor = NotificationCursor(
      createdAtRaw: '2026-10-22T10:20:30.123456+00:00',
      id: '00000000-0000-4000-8000-000000000001',
    );
    expect(notificationListParameters(cursor), {
      'p_limit': 20,
      'p_after_created_at': cursor.createdAtRaw,
      'p_after_id': cursor.id,
    });
  });

  test('parses explicit columns and preferences', () {
    final item = NotificationModels.notification({
      'notification_id': '00000000-0000-4000-8000-000000000001',
      'event_type': NotificationEventTypes.newApplication,
      'entity_id': '00000000-0000-4000-8000-000000000002',
      'data': {'job_id': '00000000-0000-4000-8000-000000000003'},
      'read_at': null,
      'created_at': '2026-10-22T10:20:30.123456+00:00',
    });
    final preferences = NotificationModels.preferences({
      'push_enabled': true,
      'new_application_push': false,
      'application_status_push': true,
      'verification_push': false,
      'urgent_requests_push': true,
    });
    expect(item.createdAtRaw, '2026-10-22T10:20:30.123456+00:00');
    expect(item.isRead, isFalse);
    expect(preferences.newApplicationPush, isFalse);
    expect(preferences.urgentRequestsPush, isTrue);
  });

  test('allows known failures and hides unknown server text', () {
    expect(notificationFailureCode('invalid_filter'), 'invalid_filter');
    expect(notificationFailureCode('database internals'), 'unknown');
  });
}
