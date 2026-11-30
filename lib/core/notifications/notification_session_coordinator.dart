import 'dart:async';

import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/usecases/observe_auth_state_use_case.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_token_use_case.dart';

class NotificationSessionCoordinator {
  NotificationSessionCoordinator({
    required ObserveAuthStateUseCase observeAuthState,
    required NotificationTokenUseCase tokenUseCase,
  }) : _observeAuthState = observeAuthState,
       _tokenUseCase = tokenUseCase;

  final ObserveAuthStateUseCase _observeAuthState;
  final NotificationTokenUseCase _tokenUseCase;
  StreamSubscription<AuthUser?>? _subscription;

  Future<void> start() async {
    if (_subscription != null) return;
    _subscription = _observeAuthState().listen((user) {
      if (user != null) unawaited(_tokenUseCase.syncCurrentToken());
    });
    if (_observeAuthState.currentUser != null) {
      await _tokenUseCase.syncCurrentToken();
    }
  }

  Future<void> handleToken(String token) =>
      _tokenUseCase.handleRefreshedToken(token);

  Future<void> retryRegistration() async {
    if (_observeAuthState.currentUser != null) {
      await _tokenUseCase.syncCurrentToken();
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
