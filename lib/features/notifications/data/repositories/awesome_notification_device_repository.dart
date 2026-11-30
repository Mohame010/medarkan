import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications_fcm/awesome_notifications_fcm.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_device_repository.dart';

class AwesomeNotificationDeviceRepository
    implements NotificationDeviceRepository {
  String? _currentToken;

  @override
  Future<ApiResult<String?>> currentToken() async {
    if (_currentToken case final token? when token.isNotEmpty) {
      return ApiResult.success(token);
    }
    try {
      if (!await AwesomeNotificationsFcm().isFirebaseAvailable) {
        return const ApiResult.success(null);
      }
      final token = await AwesomeNotificationsFcm().requestFirebaseAppToken();
      if (token.isEmpty) return const ApiResult.success(null);
      _currentToken = token;
      return ApiResult.success(token);
    } catch (_) {
      return const ApiResult.failure(NotificationFailure(code: 'token_failed'));
    }
  }

  @override
  void rememberToken(String token) {
    if (token.isNotEmpty) _currentToken = token;
  }

  @override
  Future<ApiResult<void>> subscribeToTopic(String topic) async {
    try {
      final subscribed = await AwesomeNotificationsFcm().subscribeToTopic(
        topic,
      );
      return subscribed
          ? const ApiResult.success(null)
          : const ApiResult.failure(
              NotificationFailure(code: 'topic_subscription_failed'),
            );
    } catch (_) {
      return const ApiResult.failure(
        NotificationFailure(code: 'topic_subscription_failed'),
      );
    }
  }

  @override
  Future<ApiResult<void>> unsubscribeFromTopic(String topic) async {
    try {
      final unsubscribed = await AwesomeNotificationsFcm().unsubscribeToTopic(
        topic,
      );
      return unsubscribed
          ? const ApiResult.success(null)
          : const ApiResult.failure(
              NotificationFailure(code: 'topic_subscription_failed'),
            );
    } catch (_) {
      return const ApiResult.failure(
        NotificationFailure(code: 'topic_subscription_failed'),
      );
    }
  }

  @override
  Future<ApiResult<void>> deleteToken() async {
    try {
      await AwesomeNotificationsFcm().deleteToken();
      _currentToken = null;
      return const ApiResult.success(null);
    } catch (_) {
      return const ApiResult.failure(NotificationFailure(code: 'token_failed'));
    }
  }

  @override
  Future<ApiResult<NotificationPermissionState>> permissionState() async {
    try {
      final allowed = await AwesomeNotifications().isNotificationAllowed();
      return ApiResult.success(
        allowed
            ? NotificationPermissionState.allowed
            : NotificationPermissionState.denied,
      );
    } catch (_) {
      return const ApiResult.failure(
        NotificationFailure(code: 'permission_failed'),
      );
    }
  }

  @override
  Future<ApiResult<NotificationPermissionState>> requestPermission() async {
    try {
      final allowed = await AwesomeNotifications()
          .requestPermissionToSendNotifications();
      return ApiResult.success(
        allowed
            ? NotificationPermissionState.allowed
            : NotificationPermissionState.denied,
      );
    } catch (_) {
      return const ApiResult.failure(
        NotificationFailure(code: 'permission_failed'),
      );
    }
  }

  @override
  Future<ApiResult<void>> openSettings() async {
    try {
      await AwesomeNotifications().showNotificationConfigPage();
      return const ApiResult.success(null);
    } catch (_) {
      return const ApiResult.failure(
        NotificationFailure(code: 'permission_failed'),
      );
    }
  }
}
