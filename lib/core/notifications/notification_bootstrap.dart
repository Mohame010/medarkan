import 'dart:isolate';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications_fcm/awesome_notifications_fcm.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/notifications/notification_session_coordinator.dart';
import 'package:medarkan/core/notifications/notification_tap_coordinator.dart';

abstract final class NotificationBootstrap {
  static const _actionPortName = 'medarkan_notification_actions';
  static bool _initialized = false;
  static ReceivePort? _actionPort;

  static Future<void> initialize({
    required String languageCode,
    required String jobChannelName,
    required String jobChannelDescription,
    required String accountChannelName,
    required String accountChannelDescription,
  }) async {
    if (_initialized) return;
    _initialized = true;
    _actionPort = ReceivePort();
    IsolateNameServer.removePortNameMapping(_actionPortName);
    IsolateNameServer.registerPortWithName(
      _actionPort!.sendPort,
      _actionPortName,
    );
    _actionPort!.listen((message) {
      if (message is Map) {
        sl<NotificationTapCoordinator>().handlePayload(
          message.map(
            (key, value) => MapEntry(key.toString(), value?.toString()),
          ),
        );
      }
    });

    await AwesomeNotifications().initialize(
      'resource://drawable/res_notification_icon',
      [
        NotificationChannel(
          channelKey: 'job_updates',
          channelName: jobChannelName,
          channelDescription: jobChannelDescription,
          channelShowBadge: true,
          importance: NotificationImportance.Default,
          playSound: true,
          enableVibration: true,
          defaultPrivacy: NotificationPrivacy.Private,
        ),
        NotificationChannel(
          channelKey: 'account_updates',
          channelName: accountChannelName,
          channelDescription: accountChannelDescription,
          channelShowBadge: true,
          importance: NotificationImportance.Default,
          playSound: true,
          enableVibration: true,
          defaultPrivacy: NotificationPrivacy.Private,
        ),
      ],
      debug: false,
      languageCode: languageCode,
    );
    await AwesomeNotificationsFcm().initialize(
      onFcmTokenHandle: onFcmToken,
      onFcmSilentDataHandle: onSilentData,
      debug: false,
    );
    final initial = await AwesomeNotifications().getInitialNotificationAction(
      removeFromActionEvents: true,
    );
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceived,
    );
    if (initial != null) {
      sl<NotificationTapCoordinator>().handlePayload(initial.payload);
    }
  }

  @pragma('vm:entry-point')
  static Future<void> onActionReceived(ReceivedAction action) async {
    final sendPort = IsolateNameServer.lookupPortByName(_actionPortName);
    sendPort?.send(action.payload ?? const <String, String?>{});
  }

  @pragma('vm:entry-point')
  static Future<void> onFcmToken(String token) async {
    if (token.isEmpty || !sl.isRegistered<NotificationSessionCoordinator>()) {
      return;
    }
    await sl<NotificationSessionCoordinator>().handleToken(token);
  }

  @pragma('vm:entry-point')
  static Future<void> onSilentData(FcmSilentData _) async {}

  static Future<void> dispose() async {
    _actionPort?.close();
    _actionPort = null;
    IsolateNameServer.removePortNameMapping(_actionPortName);
    _initialized = false;
  }
}
