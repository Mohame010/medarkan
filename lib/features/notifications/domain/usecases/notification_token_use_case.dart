import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_device_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';

class NotificationTokenUseCase {
  const NotificationTokenUseCase({
    required AuthRepository authRepository,
    required NotificationRepository notificationRepository,
    required NotificationDeviceRepository deviceRepository,
  }) : _authRepository = authRepository,
       _notificationRepository = notificationRepository,
       _deviceRepository = deviceRepository;

  final AuthRepository _authRepository;
  final NotificationRepository _notificationRepository;
  final NotificationDeviceRepository _deviceRepository;
  static const urgentRequestsTopic = 'urgent_requests';

  Future<ApiResult<void>> syncCurrentToken() async {
    if (_authRepository.currentUser == null) {
      return const ApiResult.success(null);
    }
    final tokenResult = await _deviceRepository.currentToken();
    final token = tokenResult.dataOrNull;
    if (tokenResult.isFailure) {
      return ApiResult.failure(tokenResult.failureOrNull!);
    }
    if (token == null || token.isEmpty) {
      return const ApiResult.success(null);
    }
    final registration = await _notificationRepository.registerToken(token);
    if (registration.isFailure) return registration;
    return _syncUrgentRequestsTopic();
  }

  Future<ApiResult<void>> handleRefreshedToken(String token) async {
    if (token.isEmpty || _authRepository.currentUser == null) {
      return const ApiResult.success(null);
    }
    _deviceRepository.rememberToken(token);
    final registration = await _notificationRepository.registerToken(token);
    if (registration.isFailure) return registration;
    return _syncUrgentRequestsTopic();
  }

  Future<ApiResult<void>> _syncUrgentRequestsTopic() async {
    final rolesResult = await _authRepository.fetchMyRoles();
    if (rolesResult.isFailure) {
      return ApiResult.failure(rolesResult.failureOrNull!);
    }
    final isPharmacist =
        rolesResult.dataOrNull?.contains('pharmacist') ?? false;
    return isPharmacist
        ? _deviceRepository.subscribeToTopic(urgentRequestsTopic)
        : _deviceRepository.unsubscribeFromTopic(urgentRequestsTopic);
  }

  Future<void> unregisterBeforeSignOut() async {
    if (_authRepository.currentUser == null) return;
    await _deviceRepository.unsubscribeFromTopic(urgentRequestsTopic);
    final token = (await _deviceRepository.currentToken()).dataOrNull;
    if (token != null && token.isNotEmpty) {
      await _notificationRepository.unregisterToken(token);
    }
    await _deviceRepository.deleteToken();
  }
}
