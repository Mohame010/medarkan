import 'dart:convert';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:medarkan/core/storage/secure_storage_service.dart';

const savedJobsBoxName = 'saved_jobs_v1';
const savedJobsEncryptionKeyName = 'saved_jobs_hive_key_v1';

class SavedJobsLocalDataSource {
  SavedJobsLocalDataSource({required SecureStorageService secureStorage})
    : _secureStorage = secureStorage;

  final SecureStorageService _secureStorage;
  Future<Box<dynamic>>? _boxFuture;

  Future<List<Map<dynamic, dynamic>>> readForUser(String userId) async {
    final box = await _box();
    final prefix = '$userId:';
    return box.keys
        .whereType<String>()
        .where((key) => key.startsWith(prefix))
        .map(box.get)
        .whereType<Map<dynamic, dynamic>>()
        .toList(growable: false);
  }

  Future<Map<dynamic, dynamic>?> readOne({
    required String userId,
    required String jobId,
  }) async {
    final box = await _box();
    final value = box.get('$userId:$jobId');
    return value is Map<dynamic, dynamic> ? value : null;
  }

  Future<void> put({
    required String userId,
    required String jobId,
    required Map<String, Object?> value,
  }) async {
    final box = await _box();
    await box.put('$userId:$jobId', value);
    await box.flush();
  }

  Future<void> delete({required String userId, required String jobId}) async {
    final box = await _box();
    await box.delete('$userId:$jobId');
    await box.flush();
  }

  Future<Box<dynamic>> _box() async {
    final opening = _boxFuture ??= _openBox();
    try {
      return await opening;
    } catch (_) {
      if (identical(_boxFuture, opening)) _boxFuture = null;
      rethrow;
    }
  }

  Future<Box<dynamic>> _openBox() async {
    await Hive.initFlutter();
    final encoded = await _secureStorage.read(savedJobsEncryptionKeyName);
    final key = encoded == null
        ? Hive.generateSecureKey()
        : base64Url.decode(encoded);
    if (key.length != 32) {
      throw const FormatException('Invalid saved jobs encryption key');
    }
    if (encoded == null) {
      await _secureStorage.write(
        savedJobsEncryptionKeyName,
        base64UrlEncode(key),
      );
    }
    return Hive.openBox<dynamic>(
      savedJobsBoxName,
      encryptionCipher: HiveAesCipher(key),
    );
  }
}
