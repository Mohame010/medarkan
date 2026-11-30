import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/storage/secure_storage_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required SecureStorageService storage})
    : _storage = storage,
      super(ThemeMode.system);

  static const _storageKey = 'app_theme_mode';
  final SecureStorageService _storage;

  Future<void> load() async {
    final value = await _storage.read(_storageKey);
    if (isClosed) return;
    emit(switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    });
  }

  Future<void> setMode(ThemeMode mode) async {
    if (state == mode) return;
    emit(mode);
    await _storage.write(_storageKey, mode.name);
  }
}
