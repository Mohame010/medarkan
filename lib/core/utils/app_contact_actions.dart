import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class AppContactActions {
  static const _channel = MethodChannel('medarkan/contact_actions');

  static Future<bool> dial(String phone) async {
    try {
      return await _channel.invokeMethod<bool>('dial', {'phone': phone}) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> openWhatsApp(String phone) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final international = digits.startsWith('0')
        ? '20${digits.substring(1)}'
        : digits;
    return launchUrl(
      Uri.parse('https://wa.me/$international'),
      mode: LaunchMode.externalApplication,
    );
  }

  static Future<bool> composeEmail(String email) => launchUrl(
    Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': 'MedArkan support'},
    ),
    mode: LaunchMode.externalApplication,
  );
}
