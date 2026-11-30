import 'package:equatable/equatable.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

enum NotificationInboxStatus { initial, loading, loaded, error }

final class NotificationInboxState extends Equatable {
  const NotificationInboxState({
    this.status = NotificationInboxStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.failureCode,
  });

  final NotificationInboxStatus status;
  final List<AppNotification> items;
  final NotificationCursor? nextCursor;
  final bool isLoadingMore;
  final String? failureCode;

  bool get hasMore => nextCursor != null;

  NotificationInboxState copyWith({
    NotificationInboxStatus? status,
    List<AppNotification>? items,
    NotificationCursor? Function()? nextCursor,
    bool? isLoadingMore,
    String? Function()? failureCode,
  }) => NotificationInboxState(
    status: status ?? this.status,
    items: items ?? this.items,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failureCode: failureCode == null ? this.failureCode : failureCode(),
  );

  @override
  List<Object?> get props => [
    status,
    items,
    nextCursor,
    isLoadingMore,
    failureCode,
  ];
}
