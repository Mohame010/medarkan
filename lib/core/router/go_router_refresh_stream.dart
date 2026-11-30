import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((state) {
      if (state is Authenticated &&
          state.registrationStatus == RegistrationStatus.resolving) {
        return;
      }
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
