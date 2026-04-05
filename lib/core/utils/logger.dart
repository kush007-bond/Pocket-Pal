import 'package:logger/logger.dart' as pkg_logger;
import 'package:pocket_pal/core/config/environment.dart';

/// Application logger wrapper.
class AppLogger {
  AppLogger._();

  static final pkg_logger.Logger _logger = pkg_logger.Logger(
    printer: pkg_logger.PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: pkg_logger.DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: EnvironmentConfig.enableLogging
        ? pkg_logger.Level.debug
        : pkg_logger.Level.warning,
  );

  /// Log debug message.
  static void d(String message, [dynamic error, StackTrace? stackTrace]) {
    if (EnvironmentConfig.enableLogging) {
      _logger.d(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log info message.
  static void i(String message, [dynamic error, StackTrace? stackTrace]) {
    if (EnvironmentConfig.enableLogging) {
      _logger.i(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log warning message.
  static void w(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  /// Log error message.
  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Log fatal/critical message.
  static void f(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }
}
