import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

abstract final class AppLogger {
  static const String _defaultTag = 'MedArkan';

  static void debug(String message, {String tag = _defaultTag}) {
    if (kDebugMode) {
      dev.log(message, name: tag, level: 500);
    }
  }

  static void info(String message, {String tag = _defaultTag}) {
    if (kDebugMode) {
      dev.log(message, name: tag, level: 800);
    }
  }

  static void warning(
    String message, {
    String tag = _defaultTag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      dev.log(
        message,
        name: tag,
        level: 900,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static void error(
    String message, {
    String tag = _defaultTag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      dev.log(
        message,
        name: tag,
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
