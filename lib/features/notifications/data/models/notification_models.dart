import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

abstract final class NotificationModels {
  static AppNotification notification(Map<String, dynamic> map) {
    final createdAtRaw = map['created_at'];
    final data = map['data'];
    if (createdAtRaw is! String || data is! Map) {
      throw const FormatException('invalid_notification');
    }
    return AppNotification(
      id: _string(map, 'notification_id'),
      eventType: _string(map, 'event_type'),
      entityId: _string(map, 'entity_id'),
      data: data.map(
        (key, value) => MapEntry(key.toString(), _stringValue(value)),
      ),
      createdAtRaw: createdAtRaw,
      createdAt: DateTime.parse(createdAtRaw),
      readAt: _date(map['read_at']),
    );
  }

  static NotificationPreferences preferences(Map<String, dynamic> map) =>
      NotificationPreferences(
        pushEnabled: _boolean(map, 'push_enabled'),
        newApplicationPush: _boolean(map, 'new_application_push'),
        applicationStatusPush: _boolean(map, 'application_status_push'),
        verificationPush: _boolean(map, 'verification_push'),
        urgentRequestsPush: _boolean(map, 'urgent_requests_push'),
        legalRequestsPush: _boolean(map, 'legal_requests_push'),
        legalUpdatesPush: _boolean(map, 'legal_updates_push'),
      );

  static String _string(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.isEmpty) {
      throw const FormatException('invalid_notification');
    }
    return value;
  }

  static String _stringValue(Object? value) {
    if (value is! String) throw const FormatException('invalid_notification');
    return value;
  }

  static bool _boolean(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! bool) throw const FormatException('invalid_preferences');
    return value;
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
