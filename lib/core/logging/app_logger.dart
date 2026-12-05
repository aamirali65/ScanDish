import 'package:flutter/foundation.dart';

/// Severity levels for the app logger.
enum LogLevel { debug, info, warning, error }

/// Where log lines are written. The app itself never picks a sink directly;
/// [AppLogger] owns the active one so tests can substitute a recording sink.
abstract class LogSink {
  void write(LogLevel level, String tag, String message,
      [Object? error, StackTrace? stack]);
}

/// Writes to Flutter's developer log. Used in debug builds.
class ConsoleLogSink implements LogSink {
  @override
  void write(LogLevel level, String tag, String message,
      [Object? error, StackTrace? stack]) {
    final prefix = switch (level) {
      LogLevel.debug => 'D',
      LogLevel.info => 'I',
      LogLevel.warning => 'W',
      LogLevel.error => 'E',
    };
    final detail = error == null ? '' : ' | $error${stack == null ? '' : '\n$stack'}';
    // ignore: avoid_print
    print('[$prefix][$tag] $message$detail');
  }
}

/// Discards everything. Used in release builds and for opt-in quietness.
class NoOpLogSink implements LogSink {
  @override
  void write(LogLevel level, String tag, String message,
      [Object? error, StackTrace? stack]) {}
}

/// Application-wide logger.
///
/// Rules (AGENTS.md §8): no PII, no tokens, no image bytes. Log structured,
/// coarse context (feature, outcome, error type) — never user data.
class AppLogger {
  AppLogger._();

  static LogSink _sink = kDebugMode ? ConsoleLogSink() : NoOpLogSink();

  /// Tests and Phase 8 telemetry can swap the sink without touching call sites.
  static set sink(LogSink value) => _sink = value;
  static LogSink get sink => _sink;

  static void d(String tag, String message) =>
      _sink.write(LogLevel.debug, tag, message);
  static void i(String tag, String message) =>
      _sink.write(LogLevel.info, tag, message);
  static void w(String tag, String message, [Object? error]) =>
      _sink.write(LogLevel.warning, tag, message, error);
  static void e(String tag, String message, [Object? error, StackTrace? stack]) =>
      _sink.write(LogLevel.error, tag, message, error, stack);
}
