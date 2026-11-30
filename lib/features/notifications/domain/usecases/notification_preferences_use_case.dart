import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_device_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';

class NotificationPreferencesUseCase {
  const NotificationPreferencesUseCase({
    required NotificationRepository repository,
    required NotificationDeviceRepository deviceRepository,
  }) : _repository = repository,
       _deviceRepository = deviceRepository;

  final NotificationRepository _repository;
  final NotificationDeviceRepository _deviceRepository;

  Future<ApiResult<NotificationPreferences>> load() =>
      _repository.getPreferences();
  Future<ApiResult<void>> save(NotificationPreferences preferences) =>
      _repository.updatePreferences(preferences);
  Future<ApiResult<NotificationPermissionState>> permissionState() =>
      _deviceRepository.permissionState();
  Future<ApiResult<NotificationPermissionState>> requestPermission() =>
      _deviceRepository.requestPermission();
  Future<ApiResult<void>> openSettings() => _deviceRepository.openSettings();
}
