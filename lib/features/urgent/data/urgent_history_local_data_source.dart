import 'dart:convert';

import 'package:medarkan/core/storage/secure_storage_service.dart';
import 'package:medarkan/features/urgent/data/urgent_models.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UrgentHistoryLocalDataSource {
  UrgentHistoryLocalDataSource({
    required SecureStorageService storage,
    required SupabaseClient client,
  }) : _storage = storage,
       _client = client;

  final SecureStorageService _storage;
  final SupabaseClient _client;

  String? get _key {
    final userId = _client.auth.currentUser?.id;
    return userId == null ? null : 'urgent_history_$userId';
  }

  Future<List<UrgentRequest>> read() async {
    final key = _key;
    if (key == null) return const [];
    final raw = await _storage.read(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final rows = jsonDecode(raw) as List<dynamic>;
      return rows
          .map((row) => UrgentModels.request(row as Map<String, dynamic>))
          .where((request) => request.isHistoryRecord)
          .toList(growable: false);
    } on FormatException {
      await _storage.delete(key);
      return const [];
    } on TypeError {
      await _storage.delete(key);
      return const [];
    }
  }

  Future<void> write(List<UrgentRequest> requests) async {
    final key = _key;
    if (key == null) return;
    final successful = requests.where((request) => request.isHistoryRecord);
    await _storage.write(
      key,
      jsonEncode(successful.map(UrgentModels.requestToJson).toList()),
    );
  }

  Future<void> delete(String requestId) async {
    final records = await read();
    await write(records.where((request) => request.id != requestId).toList());
  }
}
