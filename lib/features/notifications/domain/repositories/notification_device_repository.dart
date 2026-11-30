import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

abstract interface class NotificationDeviceRepository {
  Future<ApiResult<NotificationPermissionState>> permissionState();
  Future<ApiResult<NotificationPermissionState>> requestPermission();
  Future<ApiResult<void>> openSettings();
  Future<ApiResult<String?>> currentToken();
  void rememberToken(String token);
  Future<ApiResult<void>> subscribeToTopic(String topic);
  Future<ApiResult<void>> unsubscribeFromTopic(String topic);
  Future<ApiResult<void>> deleteToken();
}
