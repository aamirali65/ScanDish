import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'app_logger.dart';

/// Sink for fatal and non-fatal errors (crash reporting).
///
/// v1 ships with a no-op implementation that only logs locally. Phase 8 plugs
/// in Firebase Crashlytics behind this same interface — no call-site changes
/// needed (ADR-016).
abstract class CrashReporter {
  const CrashReporter();

  void reportError(dynamic error, StackTrace? stackTrace,
      {Object? context});

  void reportNonFatal(dynamic error, StackTrace? stackTrace, {Object? context});

  /// Wires Flutter's global error handlers. Call once at app start.
  void installGlobalHandlers() {
    FlutterError.onError = (details) {
      reportNonFatal(details.exception, details.stack, context: details.library);
      FlutterError.presentError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      reportError(error, stack);
      return true;
    };
  }
}

/// Development reporter: writes to [AppLogger] and, in debug builds, lets
/// Flutter surface the error banner. No PII is captured (AGENTS.md §8).
class LoggingCrashReporter extends CrashReporter {
  const LoggingCrashReporter() : super();

  static const _tag = 'crash';

  @override
  void reportError(dynamic error, StackTrace? stackTrace, {Object? context}) {
    AppLogger.e(_tag, 'Uncaught error: ${error.runtimeType}: $error', error, stackTrace);
  }

  @override
  void reportNonFatal(dynamic error, StackTrace? stackTrace, {Object? context}) {
    AppLogger.e(_tag, 'Uncaught exception: ${error.runtimeType}: $error', error, stackTrace);
  }
}

/// No-op reporter used in release builds until Crashlytics is wired in Phase 8.
class NoOpCrashReporter extends CrashReporter {
  const NoOpCrashReporter() : super();

  @override
  void reportError(dynamic error, StackTrace? stackTrace, {Object? context}) {}

  @override
  void reportNonFatal(dynamic error, StackTrace? stackTrace, {Object? context}) {}
}

/// The active reporter. Release builds default to no-op; tests can swap it.
class CrashReporting {
  CrashReporting._();

  static CrashReporter _reporter =
      kDebugMode ? const LoggingCrashReporter() : const NoOpCrashReporter();

  static CrashReporter get instance => _reporter;
  static set instance(CrashReporter value) => _reporter = value;
}
