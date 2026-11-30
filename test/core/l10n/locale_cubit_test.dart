import 'dart:ui';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/cubit/locale_state.dart';
import 'package:medarkan/core/storage/secure_storage_service.dart';

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  group('LocaleCubit', () {
    late MockSecureStorageService mockStorage;

    setUp(() {
      mockStorage = MockSecureStorageService();
    });

    test('initial state defaults to Arabic', () {
      final cubit = LocaleCubit(storage: mockStorage);
      expect(cubit.state, equals(const LocaleState(Locale('ar'))));
      expect(cubit.state.isArabic, isTrue);
      cubit.close();
    });

    blocTest<LocaleCubit, LocaleState>(
      'loads saved english locale from storage',
      setUp: () {
        when(
          () => mockStorage.read('app_locale'),
        ).thenAnswer((_) async => 'en');
      },
      build: () => LocaleCubit(storage: mockStorage),
      act: (cubit) => cubit.loadSavedLocale(),
      expect: () => [const LocaleState(Locale('en'))],
    );

    blocTest<LocaleCubit, LocaleState>(
      'sets locale and persists it',
      setUp: () {
        when(
          () => mockStorage.write('app_locale', 'en'),
        ).thenAnswer((_) async {});
      },
      build: () => LocaleCubit(storage: mockStorage),
      act: (cubit) => cubit.setLocale(const Locale('en')),
      expect: () => [const LocaleState(Locale('en'))],
      verify: (_) {
        verify(() => mockStorage.write('app_locale', 'en')).called(1);
      },
    );

    blocTest<LocaleCubit, LocaleState>(
      'toggles locale between Arabic and English',
      setUp: () {
        when(() => mockStorage.write(any(), any())).thenAnswer((_) async {});
      },
      build: () => LocaleCubit(storage: mockStorage),
      act: (cubit) => cubit.toggleLocale(),
      expect: () => [const LocaleState(Locale('en'))],
      verify: (_) {
        verify(() => mockStorage.write('app_locale', 'en')).called(1);
      },
    );
  });
}
