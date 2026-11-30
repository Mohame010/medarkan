import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/notifications/data/models/notification_models.dart';
import 'package:medarkan/features/notifications/data/repositories/notification_repository_contract.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const notificationPageSize = 20;

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  @override
  Future<ApiResult<void>> registerToken(String token) async {
    try {
      await _client.rpc<void>(
        registerDeviceTokenRpc,
        params: {'p_token': token, 'p_platform': 'android'},
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return _failure(
        'Registering notification device failed',
        error,
        stackTrace,
        redactDetails: true,
      );
    }
  }

  @override
  Future<ApiResult<void>> unregisterToken(String token) async {
    try {
      await _client.rpc<void>(
        unregisterDeviceTokenRpc,
        params: {'p_token': token},
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return _failure(
        'Unregistering notification device failed',
        error,
        stackTrace,
        redactDetails: true,
      );
    }
  }

  @override
  Future<ApiResult<NotificationPreferences>> getPreferences() async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        getNotificationPreferencesRpc,
      );
      if (rows.isEmpty) {
        return const ApiResult.failure(NotificationFailure(code: 'unknown'));
      }
      return ApiResult.success(
        NotificationModels.preferences(rows.first as Map<String, dynamic>),
      );
    } catch (error, stackTrace) {
      return _failure(
        'Loading notification preferences failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<ApiResult<void>> updatePreferences(
    NotificationPreferences preferences,
  ) async {
    try {
      await _client.rpc<void>(
        updateNotificationPreferencesRpc,
        params: {
          'p_push_enabled': preferences.pushEnabled,
          'p_new_application_push': preferences.newApplicationPush,
          'p_application_status_push': preferences.applicationStatusPush,
          'p_verification_push': preferences.verificationPush,
          'p_urgent_requests_push': preferences.urgentRequestsPush,
          'p_legal_requests_push': preferences.legalRequestsPush,
          'p_legal_updates_push': preferences.legalUpdatesPush,
        },
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return _failure(
        'Updating notification preferences failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<ApiResult<NotificationPage>> list({NotificationCursor? after}) async {
    if (after != null &&
        (!isUuid(after.id) || DateTime.tryParse(after.createdAtRaw) == null)) {
      return const ApiResult.failure(
        NotificationFailure(code: 'invalid_filter'),
      );
    }
    try {
      final rows = await _client.rpc<List<dynamic>>(
        listNotificationsRpc,
        params: notificationListParameters(after),
      );
      final items = rows
          .map(
            (row) =>
                NotificationModels.notification(row as Map<String, dynamic>),
          )
          .toList(growable: false);
      final nextCursor = items.length == notificationPageSize
          ? NotificationCursor(
              createdAtRaw: items.last.createdAtRaw,
              id: items.last.id,
            )
          : null;
      return ApiResult.success(
        NotificationPage(items: items, nextCursor: nextCursor),
      );
    } catch (error, stackTrace) {
      return _failure('Loading notifications failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<int>> getUnreadCount() async {
    try {
      final count = await _client.rpc<int>(getUnreadNotificationCountRpc);
      return ApiResult.success(count);
    } catch (error, stackTrace) {
      return _failure(
        'Loading unread notification count failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<ApiResult<void>> markRead(String notificationId) async {
    if (!isUuid(notificationId)) {
      return const ApiResult.failure(
        NotificationFailure(code: 'notification_not_found'),
      );
    }
    try {
      await _client.rpc<void>(
        markNotificationReadRpc,
        params: {'p_notification_id': notificationId},
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return _failure('Marking notification read failed', error, stackTrace);
    }
  }

  @override
  Future<ApiResult<int>> markAllRead() async {
    try {
      final count = await _client.rpc<int>(markAllNotificationsReadRpc);
      return ApiResult.success(count);
    } catch (error, stackTrace) {
      return _failure(
        'Marking all notifications read failed',
        error,
        stackTrace,
      );
    }
  }

  static ApiResult<T> _failure<T>(
    String logMessage,
    Object error,
    StackTrace stackTrace, {
    bool redactDetails = false,
  }) {
    if (error is SocketException) {
      return const ApiResult.failure(NetworkFailure(code: 'offline'));
    }
    if (error is PostgrestException) {
      final code = notificationFailureCode(error.message);
      return ApiResult.failure(NotificationFailure(code: code));
    }
    if (redactDetails) {
      AppLogger.error(logMessage);
    } else {
      AppLogger.error(logMessage, error: error, stackTrace: stackTrace);
    }
    return const ApiResult.failure(NotificationFailure(code: 'unknown'));
  }
}
