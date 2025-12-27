
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Show beautiful log
class LoggerUtil {
  const LoggerUtil();

  static final Logger _infoLogger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      lineLength: 150,
      dateTimeFormat: DateTimeFormat.onlyTime,
      errorMethodCount: 0,
    ),
    level: Level.info,
  );
  static final Logger _errorLogger = Logger(
    printer: PrettyPrinter(
      methodCount: 4,
      lineLength: 150,
      dateTimeFormat: DateTimeFormat.onlyTime,
      errorMethodCount: 8,
    ),
    level: Level.error,
  );
  static final Logger _debugLogger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      lineLength: 150,
      dateTimeFormat: DateTimeFormat.onlyTime,
      errorMethodCount: 8,
    ),
    level: Level.debug,
  );

  /// Show Info log
  static void info(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _infoLogger.i(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Show Error log
  static void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _errorLogger.e(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Show Debug log
  static void debug(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _debugLogger.d(message, error: error, stackTrace: stackTrace);
    }
  }
}
