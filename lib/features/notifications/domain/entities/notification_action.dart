import 'package:equatable/equatable.dart';

final class NotificationAction extends Equatable {
  const NotificationAction({
    required this.notificationId,
    required this.eventType,
    required this.entityId,
    required this.data,
  });

  final String notificationId;
  final String eventType;
  final String entityId;
  final Map<String, String> data;

  @override
  List<Object?> get props => [notificationId, eventType, entityId, data];
}
