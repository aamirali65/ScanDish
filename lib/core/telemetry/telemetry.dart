import '../logging/app_logger.dart';

/// Coarse analytics event names. Keep the set small and stable.
class TelemetryEvent {
  TelemetryEvent._();

  static const String appOpen = 'app_open';
  static const String onboardingComplete = 'onboarding_complete';
  static const String scanStarted = 'scan_started';
  static const String scanCompleted = 'scan_completed';
  static const String scanFailed = 'scan_failed';
  static const String scanLimitReached = 'scan_limit_reached';
  static const String paywallShown = 'paywall_shown';
  static const String purchaseCompleted = 'purchase_completed';
  static const String purchaseRestored = 'purchase_restored';
  static const String chatMessageSent = 'chat_message_sent';
  static const String recipeOpened = 'recipe_opened';
  static const String favouriteToggled = 'favourite_toggled';
}

/// Analytics boundary.
///
/// Phase 6 logs to [AppLogger]; Phase 8 swaps in Firebase Analytics behind this
/// interface. Properties must stay coarse: event outcome, plan id, counts.
/// Never pass device ids, emails, recipe text or image data (AGENTS.md §8).
abstract class Telemetry {
  void track(String event, {Map<String, Object?> properties = const {}});
}

/// Discards events. Used in tests and when analytics consent is absent.
class NoOpTelemetry implements Telemetry {
  const NoOpTelemetry();

  @override
  void track(String event, {Map<String, Object?> properties = const {}}) {}
}

/// Writes events to the app log in debug builds and is silent in release,
/// because [AppLogger] installs a no-op sink there.
class LoggingTelemetry implements Telemetry {
  const LoggingTelemetry();

  @override
  void track(String event, {Map<String, Object?> properties = const {}}) {
    final details = properties.isEmpty
        ? ''
        : ' ${properties.entries.map((entry) => '${entry.key}=${entry.value}').join(' ')}';
    AppLogger.i('telemetry', '$event$details');
  }
}
