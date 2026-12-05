/// Environment configuration for ScanDish.
///
/// Values are supplied at compile-time via `--dart-define` flags or a build script.
/// Client-side SDK keys and endpoints reside here, while secret keys (such as the
/// Gemini API key) exist ONLY on the Cloudflare Worker backend.
class AppConfig {
  AppConfig._();

  /// Environment mode: 'development', 'staging', or 'production'.
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );

  /// Base URL of the Cloudflare Worker backend.
  static const String workerBaseUrl = String.fromEnvironment(
    'WORKER_BASE_URL',
    defaultValue: 'https://scandish-api.aamirdev.workers.dev',
  );

  /// RevenueCat public SDK key.
  static const String revenueCatApiKey = String.fromEnvironment(
    'REVENUECAT_API_KEY',
    defaultValue: '',
  );

  /// AdMob Banner Ad Unit ID (defaults to Google test unit ID for Android).
  static const String adMobBannerId = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111',
  );

  /// AdMob Interstitial Ad Unit ID (defaults to Google test unit ID for Android).
  static const String adMobInterstitialId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712',
  );

  static bool get isDevelopment => environment == 'development';
  static bool get isStaging => environment == 'staging';
  static bool get isProduction => environment == 'production';

  /// True if the Cloudflare Worker URL is set and non-empty.
  static bool get isWorkerConfigured => workerBaseUrl.isNotEmpty;

  /// True if a RevenueCat SDK key is configured.
  static bool get isRevenueCatConfigured => revenueCatApiKey.isNotEmpty;
}
