import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_preferences_use_case.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockPreferencesUseCase extends Mock
    implements NotificationPreferencesUseCase {}

void main() {
  const preferences = NotificationPreferences.enabled();
  late _MockPreferencesUseCase useCase;

  setUp(() {
    useCase = _MockPreferencesUseCase();
    registerFallbackValue(preferences);
  });

  blocTest<NotificationPreferencesCubit, NotificationPreferencesState>(
    'loads server preferences and Android permission state',
    build: () {
      when(
        () => useCase.load(),
      ).thenAnswer((_) async => const ApiResult.success(preferences));
      when(() => useCase.permissionState()).thenAnswer(
        (_) async =>
            const ApiResult.success(NotificationPermissionState.denied),
      );
      return NotificationPreferencesCubit(preferences: useCase);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const NotificationPreferencesState(
        status: NotificationPreferencesStatus.loading,
      ),
      const NotificationPreferencesState(
        status: NotificationPreferencesStatus.loaded,
        permission: NotificationPermissionState.denied,
        isInitialized: true,
      ),
    ],
  );

  blocTest<NotificationPreferencesCubit, NotificationPreferencesState>(
    'restores the previous value when saving fails',
    build: () {
      when(() => useCase.save(any())).thenAnswer(
        (_) async => const ApiResult.failure(NetworkFailure(code: 'offline')),
      );
      return NotificationPreferencesCubit(preferences: useCase);
    },
    act: (cubit) =>
        cubit.update(preferences.copyWith(newApplicationPush: false)),
    expect: () => [
      NotificationPreferencesState(
        status: NotificationPreferencesStatus.saving,
        preferences: preferences.copyWith(newApplicationPush: false),
      ),
      const NotificationPreferencesState(
        status: NotificationPreferencesStatus.error,
        failureCode: 'offline',
      ),
    ],
  );

  test(
    'returns denied without enabling push when permission is rejected',
    () async {
      when(() => useCase.requestPermission()).thenAnswer(
        (_) async =>
            const ApiResult.success(NotificationPermissionState.denied),
      );
      final cubit = NotificationPreferencesCubit(preferences: useCase);
      addTearDown(cubit.close);

      expect(await cubit.requestPermission(), isFalse);
      expect(cubit.state.permission, NotificationPermissionState.denied);
    },
  );

  blocTest<NotificationPreferencesCubit, NotificationPreferencesState>(
    'hides an unknown preferences failure behind a stable code',
    build: () {
      when(() => useCase.load()).thenAnswer(
        (_) async =>
            const ApiResult.failure(NotificationFailure(code: 'unknown')),
      );
      when(() => useCase.permissionState()).thenAnswer(
        (_) async =>
            const ApiResult.success(NotificationPermissionState.allowed),
      );
      return NotificationPreferencesCubit(preferences: useCase);
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.status, NotificationPreferencesStatus.error);
      expect(cubit.state.failureCode, 'unknown');
    },
  );
}
