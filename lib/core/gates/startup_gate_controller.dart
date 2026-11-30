import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_gate_config.dart';
import 'app_gate_service.dart';

class StartupGateController extends ChangeNotifier {
  StartupGateController(this._service);

  final AppGateService _service;
  AppGateConfig _config = const AppGateConfig();
  bool _isRetrying = false;

  AppGateConfig get config => _config;
  bool get isRetrying => _isRetrying;

  Future<void> load() async {
    try {
      final config = await _service.load().timeout(const Duration(seconds: 4));
      _config = config;
      notifyListeners();
    } on TimeoutException {
      // Network is optional at startup. Keep the normal app available offline.
    } catch (_) {
      // A failed remote gate check must never keep the splash screen open.
    }
  }

  Future<void> retry() async {
    if (_isRetrying) return;
    _isRetrying = true;
    notifyListeners();
    try {
      await load();
    } finally {
      _isRetrying = false;
      notifyListeners();
    }
  }
}
