import 'package:equatable/equatable.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

enum NotificationPreferencesStatus { initial, loading, loaded, saving, error }

final class NotificationPreferencesState extends Equatable {
  const NotificationPreferencesState({
    this.status = NotificationPreferencesStatus.initial,
    this.preferences = const NotificationPreferences.enabled(),
    this.permission = NotificationPermissionState.denied,
    this.failureCode,
    this.isInitialized = false,
  });

  final NotificationPreferencesStatus status;
  final NotificationPreferences preferences;
  final NotificationPermissionState permission;
  final String? failureCode;
  final bool isInitialized;

  NotificationPreferencesState copyWith({
    NotificationPreferencesStatus? status,
    NotificationPreferences? preferences,
    NotificationPermissionState? permission,
    String? Function()? failureCode,
    bool? isInitialized,
  }) => NotificationPreferencesState(
    status: status ?? this.status,
    preferences: preferences ?? this.preferences,
    permission: permission ?? this.permission,
    failureCode: failureCode == null ? this.failureCode : failureCode(),
    isInitialized: isInitialized ?? this.isInitialized,
  );

  @override
  List<Object?> get props => [
    status,
    preferences,
    permission,
    failureCode,
    isInitialized,
  ];
}
