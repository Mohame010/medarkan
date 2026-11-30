import 'package:medarkan/core/storage/secure_storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseSecureStorage extends LocalStorage {
  SupabaseSecureStorage({
    required this.persistSessionKey,
    SecureStorageService? secureStorage,
  }) : _secureStorage = secureStorage ?? SecureStorageService();

  final String persistSessionKey;
  final SecureStorageService _secureStorage;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() =>
      _secureStorage.containsKey(persistSessionKey);

  @override
  Future<String?> accessToken() => _secureStorage.read(persistSessionKey);

  @override
  Future<void> removePersistedSession() =>
      _secureStorage.delete(persistSessionKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _secureStorage.write(persistSessionKey, persistSessionString);
}
