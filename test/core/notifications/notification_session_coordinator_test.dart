import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/notifications/notification_session_coordinator.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/usecases/observe_auth_state_use_case.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_token_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockObserveAuthState extends Mock implements ObserveAuthStateUseCase {}

class _MockTokenUseCase extends Mock implements NotificationTokenUseCase {}

void main() {
  const user = AuthUser(id: 'user-id');
  late StreamController<AuthUser?> authChanges;
  late _MockObserveAuthState observeAuthState;
  late _MockTokenUseCase tokenUseCase;

  setUp(() {
    authChanges = StreamController<AuthUser?>();
    observeAuthState = _MockObserveAuthState();
    tokenUseCase = _MockTokenUseCase();
    when(() => observeAuthState()).thenAnswer((_) => authChanges.stream);
    when(
      () => tokenUseCase.syncCurrentToken(),
    ).thenAnswer((_) async => const ApiResult.success(null));
  });

  tearDown(() => authChanges.close());

  test('syncs on authenticated startup, login, and explicit retry', () async {
    when(() => observeAuthState.currentUser).thenReturn(user);
    final coordinator = NotificationSessionCoordinator(
      observeAuthState: observeAuthState,
      tokenUseCase: tokenUseCase,
    );

    await coordinator.start();
    authChanges.add(user);
    await Future<void>.delayed(Duration.zero);
    await coordinator.retryRegistration();

    verify(() => tokenUseCase.syncCurrentToken()).called(3);
    await coordinator.dispose();
  });

  test('does not sync on unauthenticated startup or retry', () async {
    when(() => observeAuthState.currentUser).thenReturn(null);
    final coordinator = NotificationSessionCoordinator(
      observeAuthState: observeAuthState,
      tokenUseCase: tokenUseCase,
    );

    await coordinator.start();
    await coordinator.retryRegistration();

    verifyNever(() => tokenUseCase.syncCurrentToken());
    await coordinator.dispose();
  });
}
