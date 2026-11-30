import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_device_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_token_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockNotificationRepository extends Mock
    implements NotificationRepository {}

class _MockDeviceRepository extends Mock
    implements NotificationDeviceRepository {}

void main() {
  late _MockAuthRepository auth;
  late _MockNotificationRepository notifications;
  late _MockDeviceRepository device;
  late NotificationTokenUseCase useCase;

  setUp(() {
    auth = _MockAuthRepository();
    notifications = _MockNotificationRepository();
    device = _MockDeviceRepository();
    useCase = NotificationTokenUseCase(
      authRepository: auth,
      notificationRepository: notifications,
      deviceRepository: device,
    );
    when(
      () => auth.fetchMyRoles(),
    ).thenAnswer((_) async => const ApiResult.success([]));
    when(
      () => device.subscribeToTopic(any()),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(
      () => device.unsubscribeFromTopic(any()),
    ).thenAnswer((_) async => const ApiResult.success(null));
  });

  test('registers the current token only for an authenticated user', () async {
    when(() => auth.currentUser).thenReturn(const AuthUser(id: _userId));
    when(
      () => device.currentToken(),
    ).thenAnswer((_) async => const ApiResult.success(_token));
    when(
      () => notifications.registerToken(_token),
    ).thenAnswer((_) async => const ApiResult.success(null));

    await useCase.syncCurrentToken();

    verify(() => notifications.registerToken(_token)).called(1);
    verify(
      () => device.unsubscribeFromTopic(
        NotificationTokenUseCase.urgentRequestsTopic,
      ),
    ).called(1);
  });

  test('subscribes pharmacist accounts to urgent requests topic', () async {
    when(() => auth.currentUser).thenReturn(const AuthUser(id: _userId));
    when(
      () => auth.fetchMyRoles(),
    ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));
    when(
      () => device.currentToken(),
    ).thenAnswer((_) async => const ApiResult.success(_token));
    when(
      () => notifications.registerToken(_token),
    ).thenAnswer((_) async => const ApiResult.success(null));

    await useCase.syncCurrentToken();

    verify(
      () => device.subscribeToTopic(
        NotificationTokenUseCase.urgentRequestsTopic,
      ),
    ).called(1);
    verifyNever(() => device.unsubscribeFromTopic(any()));
  });

  test('ignores an unauthenticated token refresh without leaking it', () async {
    when(() => auth.currentUser).thenReturn(null);

    await useCase.handleRefreshedToken(_token);

    verifyNever(() => device.rememberToken(any()));
    verifyNever(() => notifications.registerToken(any()));
  });

  test(
    'returns registration failure without changing authentication',
    () async {
      when(() => auth.currentUser).thenReturn(const AuthUser(id: _userId));
      when(
        () => device.currentToken(),
      ).thenAnswer((_) async => const ApiResult.success(_token));
      when(() => notifications.registerToken(_token)).thenAnswer(
        (_) async =>
            const ApiResult.failure(NotificationFailure(code: 'unknown')),
      );

      final result = await useCase.syncCurrentToken();

      expect(result.isFailure, isTrue);
      verifyNever(() => auth.signOut());
    },
  );

  test('unregisters before deleting the local token on logout', () async {
    when(() => auth.currentUser).thenReturn(const AuthUser(id: _userId));
    when(
      () => device.currentToken(),
    ).thenAnswer((_) async => const ApiResult.success(_token));
    when(
      () => notifications.unregisterToken(_token),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(
      () => device.deleteToken(),
    ).thenAnswer((_) async => const ApiResult.success(null));

    await useCase.unregisterBeforeSignOut();

    verifyInOrder([
      () => device.unsubscribeFromTopic(
        NotificationTokenUseCase.urgentRequestsTopic,
      ),
      () => notifications.unregisterToken(_token),
      () => device.deleteToken(),
    ]);
  });
}

const _userId = '00000000-0000-4000-8000-000000000001';
const _token = 'a-very-long-firebase-registration-token';
