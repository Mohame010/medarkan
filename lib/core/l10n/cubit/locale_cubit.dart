import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/cubit/locale_state.dart';
import 'package:medarkan/core/storage/secure_storage_service.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit({required SecureStorageService storage})
    : _storage = storage,
      super(const LocaleState(Locale('ar')));

  static const String _storageKey = 'app_locale';
  final SecureStorageService _storage;

  Future<void> loadSavedLocale() async {
    final code = await _storage.read(_storageKey);
    if (isClosed) return;
    if (code == 'en') {
      emit(const LocaleState(Locale('en')));
    } else {
      emit(const LocaleState(Locale('ar')));
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (state.locale == locale) return;
    emit(LocaleState(locale));
    await _storage.write(_storageKey, locale.languageCode);
  }

  Future<void> toggleLocale() async {
    final nextLocale = state.isArabic ? const Locale('en') : const Locale('ar');
    await setLocale(nextLocale);
  }
}
