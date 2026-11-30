import 'dart:convert';

import 'package:medarkan/core/storage/secure_storage_service.dart';

class OtpRequestLimiter {
  OtpRequestLimiter({
    required SecureStorageService storage,
    DateTime Function()? now,
  }) : _storage = storage,
       _now = now ?? DateTime.now;

  static const maxRequests = 3;
  static const window = Duration(hours: 1);
  static const _storagePrefix = 'otp_successes_v1';

  final SecureStorageService _storage;
  final DateTime Function() _now;

  Future<int?> retryAfterSeconds({
    required String identifier,
    required String channel,
  }) async {
    final timestamps = await _recentTimestamps(identifier, channel);
    if (timestamps.length < maxRequests) return null;

    final retryAt = timestamps.first.add(window);
    final remaining = retryAt.difference(_now().toUtc()).inSeconds;
    return remaining > 0 ? remaining : null;
  }

  Future<void> recordSuccess({
    required String identifier,
    required String channel,
  }) async {
    final timestamps = await _recentTimestamps(identifier, channel)
      ..add(_now().toUtc());
    await _writeTimestamps(identifier, channel, timestamps);
  }

  Future<List<DateTime>> _recentTimestamps(
    String identifier,
    String channel,
  ) async {
    final key = _key(identifier, channel);
    final raw = await _storage.read(key);
    if (raw == null) return <DateTime>[];

    try {
      final cutoff = _now().toUtc().subtract(window);
      final timestamps =
          (jsonDecode(raw) as List<dynamic>)
              .map(
                (value) => DateTime.fromMillisecondsSinceEpoch(
                  value as int,
                  isUtc: true,
                ),
              )
              .where((timestamp) => timestamp.isAfter(cutoff))
              .toList()
            ..sort();
      await _writeTimestamps(identifier, channel, timestamps);
      return timestamps;
    } on FormatException {
      await _storage.delete(key);
      return <DateTime>[];
    } on TypeError {
      await _storage.delete(key);
      return <DateTime>[];
    }
  }

  Future<void> _writeTimestamps(
    String identifier,
    String channel,
    List<DateTime> timestamps,
  ) {
    return _storage.write(
      _key(identifier, channel),
      jsonEncode(
        timestamps
            .map((timestamp) => timestamp.millisecondsSinceEpoch)
            .toList(),
      ),
    );
  }

  String _key(String identifier, String channel) {
    final normalized = channel == 'email'
        ? identifier.trim().toLowerCase()
        : identifier.trim();
    final encoded = base64Url.encode(utf8.encode(normalized));
    return '${_storagePrefix}_${channel}_$encoded';
  }
}

final class OtpRateLimitException implements Exception {
  const OtpRateLimitException(this.retryAfterSeconds);

  final int retryAfterSeconds;
}
