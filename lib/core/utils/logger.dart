// lib/core/utils/logger.dart

// Layer: core — application-wide logging facade.

import 'package:logger/logger.dart';

/// Facade around [Logger] from `package:logger`.
///
/// Use static helpers [AppLogger.d], [AppLogger.i], [AppLogger.w], and
/// [AppLogger.e] instead of [print] in application code.
final class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger();

  /// Debug-level log.
  static void d(String message) => _logger.d(message);

  /// Info-level log.
  static void i(String message) => _logger.i(message);

  /// Warning-level log.
  static void w(String message) => _logger.w(message);

  /// Error-level log with optional [error] and [stackTrace].
  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
