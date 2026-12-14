import '../config/app_config.dart';

/// Ad boundary.
///
/// Phase 6 renders a labelled placeholder so the free-tier layout is final and
/// no ad request is made. Phase 8 adds `google_mobile_ads` and returns a real
/// banner for [bannerUnitId] behind this interface.
abstract class AdService {
  bool get adsAvailable;

  /// Google test unit ids until the AdMob app is registered (Phase 8).
  String get bannerUnitId;
  String get interstitialUnitId;
}

/// Used for premium users, tests and any build without AdMob configured.
class NoOpAdService implements AdService {
  const NoOpAdService();

  @override
  bool get adsAvailable => false;

  @override
  String get bannerUnitId => '';

  @override
  String get interstitialUnitId => '';
}

/// Free-tier stand-in: the slot exists, the network request does not.
class TestAdService implements AdService {
  const TestAdService();

  @override
  bool get adsAvailable => true;

  @override
  String get bannerUnitId => AppConfig.adMobBannerId;

  @override
  String get interstitialUnitId => AppConfig.adMobInterstitialId;
}
